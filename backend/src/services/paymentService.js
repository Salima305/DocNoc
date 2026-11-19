const crypto = require("crypto");
const Razorpay = require("razorpay");
const mongoose = require("mongoose");

const BookingReservation = require("../models/BookingReservation");
const Availability = require("../models/Availability");
const Appointment = require("../models/Appointment");

const razorpay = new Razorpay({
  key_id: process.env.RAZORPAY_KEY_ID,
  key_secret: process.env.RAZORPAY_KEY_SECRET,
});

const createPaymentOrder = async (patientId, reservationId) => {
  const reservation = await BookingReservation.findOne({
    _id: reservationId,
    patientId,
    status: "Pending",
    expiresAt: { $gt: new Date() },
  });

  if (!reservation) {
    const error = new Error("Reservation not found or payment window expired");
    error.statusCode = 409;
    throw error;
  }

  const order = await razorpay.orders.create({
    amount: Math.round(reservation.amount * 100),
    currency: reservation.currency,
    receipt: String(reservation._id),
    notes: {
      reservationId: String(reservation._id),
      patientId: String(patientId),
    },
  });

  const updated = await BookingReservation.findOneAndUpdate(
    {
      _id: reservation._id,
      status: "Pending",
      expiresAt: { $gt: new Date() },
    },
    {
      $set: { gatewayOrderId: order.id },
    },
    { new: true },
  );

  if (!updated) {
    const error = new Error("Reservation expired during payment setup");
    error.statusCode = 409;
    throw error;
  }

  return {
    orderId: order.id,
    amount: order.amount,
    currency: order.currency,
    keyId: process.env.RAZORPAY_KEY_ID,
    expiresAt: updated.expiresAt,
  };
};

const verifyPayment = async ({
  patientId,
  reservationId,
  razorpayOrderId,
  razorpayPaymentId,
  razorpaySignature,
}) => {
  const reservation = await BookingReservation.findOne({
    _id: reservationId,
    patientId,
  });

  if (!reservation) {
    const error = new Error("Reservation not found");
    error.statusCode = 404;
    throw error;
  }

  if (reservation.status === "Paid") {
    const existingAppointment = await Appointment.findOne({
      availabilityId: reservation.availabilityId,
    });

    if (existingAppointment) return existingAppointment;
  }

  if (
    !reservation.gatewayOrderId ||
    reservation.gatewayOrderId !== razorpayOrderId
  ) {
    const error = new Error("Payment order mismatch");
    error.statusCode = 400;
    throw error;
  }

  // Verify Razorpay signature using the backend secret.
  const expectedSignature = crypto
    .createHmac("sha256", process.env.RAZORPAY_KEY_SECRET)
    .update(`${razorpayOrderId}|${razorpayPaymentId}`)
    .digest("hex");

  const received = Buffer.from(razorpaySignature, "hex");
  const expected = Buffer.from(expectedSignature, "hex");

  if (
    received.length !== expected.length ||
    !crypto.timingSafeEqual(received, expected)
  ) {
    const error = new Error("Invalid payment signature");
    error.statusCode = 400;
    throw error;
  }

  // Signature verification alone is not enough.
  // Confirm captured payment status directly with Razorpay.
  const payment = await razorpay.payments.fetch(razorpayPaymentId);

  if (
    payment.order_id !== razorpayOrderId ||
    payment.status !== "captured" ||
    payment.amount !== Math.round(reservation.amount * 100) ||
    payment.currency !== reservation.currency
  ) {
    const error = new Error("Payment has not been successfully captured");
    error.statusCode = 400;
    throw error;
  }

  // A delayed successful payment cannot take a slot
  // that has already expired or been assigned elsewhere.
  if (reservation.status !== "Pending" || reservation.expiresAt <= new Date()) {
    await BookingReservation.findOneAndUpdate(
      {
        _id: reservation._id,
        status: { $in: ["Pending", "Expired"] },
      },
      {
        $set: {
          status: "RefundRequired",
          gatewayPaymentId: razorpayPaymentId,
        },
      },
    );

    const error = new Error(
      "Payment received after reservation expiry. Refund reconciliation required.",
    );
    error.statusCode = 409;
    throw error;
  }

  const session = await mongoose.startSession();

  try {
    let appointment;

    await session.withTransaction(async () => {
      const paidReservation = await BookingReservation.findOneAndUpdate(
        {
          _id: reservation._id,
          patientId,
          status: "Pending",
          expiresAt: { $gt: new Date() },
          gatewayOrderId: razorpayOrderId,
        },
        {
          $set: {
            status: "Paid",
            gatewayPaymentId: razorpayPaymentId,
          },
        },
        { new: true, session },
      );

      if (!paidReservation) {
        throw new Error("Reservation is no longer valid");
      }

      const bookedSlot = await Availability.findOneAndUpdate(
        {
          _id: reservation.availabilityId,
          status: "Reserved",
          reservedByPatientId: patientId,
          reservationExpiresAt: { $gt: new Date() },
        },
        {
          $set: {
            status: "Booked",
            reservedByPatientId: null,
            reservationExpiresAt: null,
          },
        },
        { new: true, session },
      );

      if (!bookedSlot) {
        throw new Error("Reserved appointment slot is no longer available");
      }

      const [createdAppointment] = await Appointment.create(
        [
          {
            patientId,
            doctorId: reservation.doctorId,
            availabilityId: reservation.availabilityId,
            consultationFee: reservation.amount,
            status: "Confirmed",
            paymentStatus: "Paid",
          },
        ],
        { session },
      );

      appointment = createdAppointment;
    });

    return appointment;
  } catch (error) {
    // A captured payment without a valid slot needs reconciliation.
    await BookingReservation.findOneAndUpdate(
      {
        _id: reservation._id,
        status: "Pending",
      },
      {
        $set: {
          status: "RefundRequired",
          gatewayPaymentId: razorpayPaymentId,
        },
      },
    );

    throw error;
  } finally {
    await session.endSession();
  }
};

module.exports = {
  createPaymentOrder,
  verifyPayment,
};

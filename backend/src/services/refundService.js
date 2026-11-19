const Razorpay = require("razorpay");

const Refund = require("../models/Refund");
const BookingReservation = require("../models/BookingReservation");
const Appointment = require("../models/Appointment");

const razorpay = new Razorpay({
  key_id: process.env.RAZORPAY_KEY_ID,
  key_secret: process.env.RAZORPAY_KEY_SECRET,
});

// Create refund requests for successful payments that could not
// be converted into confirmed appointments.
const syncFailedConfirmationRefunds = async () => {
  const reservations = await BookingReservation.find({
    status: "RefundRequired",
    gatewayPaymentId: { $type: "string" },
  });

  for (const reservation of reservations) {
    await Refund.updateOne(
      { bookingReservationId: reservation._id },
      {
        $setOnInsert: {
          bookingReservationId: reservation._id,
          patientId: reservation.patientId,
          amount: reservation.amount,
          currency: reservation.currency,
          reason: "APPOINTMENT_CONFIRMATION_FAILED",
          status: "Pending",
        },
      },
      { upsert: true },
    );
  }
};

// Admin: view refund records.
const getRefunds = async () => {
  await syncFailedConfirmationRefunds();

  return Refund.find()
    .populate("patientId", "name email")
    .populate("bookingReservationId")
    .sort({ createdAt: -1 });
};

// Admin: process a full refund.
const processRefund = async (refundId) => {
  const refund = await Refund.findOneAndUpdate(
    {
      _id: refundId,
      status: "Pending",
    },
    {
      $set: { status: "Processing" },
    },
    { new: true },
  );

  if (!refund) {
    const error = new Error("Refund not found or is already being processed");
    error.statusCode = 409;
    throw error;
  }

  try {
    const reservation = await BookingReservation.findById(
      refund.bookingReservationId,
    );

    if (
      !reservation ||
      reservation.status !== "RefundRequired" ||
      !reservation.gatewayPaymentId
    ) {
      throw new Error("No eligible captured payment found for this refund");
    }

    const gatewayRefund = await razorpay.payments.refund(
      reservation.gatewayPaymentId,
      {
        amount: Math.round(refund.amount * 100),
        notes: {
          reservationId: String(reservation._id),
          refundId: String(refund._id),
          reason: refund.reason,
        },
      },
    );

    refund.status = "Processed";
    refund.gatewayRefundId = gatewayRefund.id;
    refund.processedAt = new Date();
    await refund.save();

    await BookingReservation.findByIdAndUpdate(reservation._id, {
      $set: { status: "Refunded" },
    });

    await Appointment.findOneAndUpdate(
      {
        patientId: reservation.patientId,
        availabilityId: reservation.availabilityId,
      },
      {
        $set: { paymentStatus: "Refunded" },
      },
    );

    return refund;
  } catch (error) {
    refund.status = "Failed";
    await refund.save();
    throw error;
  }
};

module.exports = {
  getRefunds,
  processRefund,
  syncFailedConfirmationRefunds,
};

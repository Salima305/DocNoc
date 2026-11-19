const Appointment = require("../models/Appointment");
const Availability = require("../models/Availability");
const DoctorProfile = require("../models/DoctorProfile");
const BookingReservation = require("../models/BookingReservation");
const Refund = require("../models/Refund");
const Prescription = require("../models/Prescription");

const PAYMENT_WINDOW_MINUTES = 7;

const createBookingReservation = async (patientId, availabilityId) => {
  const now = new Date();

  // First release expired reservations.
  await releaseExpiredReservations();

  // Verify that the selected slot belongs to an approved doctor.
  const slot = await Availability.findOne({
    _id: availabilityId,
    startTime: { $gt: now },
    status: "Available",
  });

  if (!slot) {
    const error = new Error("Slot is unavailable or already reserved");
    error.statusCode = 409;
    throw error;
  }

  const profile = await DoctorProfile.findOne({
    userId: slot.doctorId,
    verificationStatus: "Approved",
  });

  if (!profile) {
    const error = new Error("Approved doctor profile not found");
    error.statusCode = 404;
    throw error;
  }

  const expiresAt = new Date(
    now.getTime() + PAYMENT_WINDOW_MINUTES * 60 * 1000,
  );

  // Atomic operation: only one patient can reserve this slot.
  const reservedSlot = await Availability.findOneAndUpdate(
    {
      _id: availabilityId,
      status: "Available",
      startTime: { $gt: now },
    },
    {
      $set: {
        status: "Reserved",
        reservedByPatientId: patientId,
        reservationExpiresAt: expiresAt,
      },
    },
    { new: true },
  );

  if (!reservedSlot) {
    const error = new Error(
      "This appointment slot has just been reserved by another patient",
    );
    error.statusCode = 409;
    throw error;
  }

  try {
    const reservation = await BookingReservation.create({
      patientId,
      doctorId: reservedSlot.doctorId,
      availabilityId: reservedSlot._id,
      amount: profile.consultationFee,
      currency: "INR",
      status: "Pending",
      expiresAt,
    });

    return {
      reservation,
      slot: reservedSlot,
    };
  } catch (error) {
    // Roll back the slot if reservation creation fails.
    await Availability.findOneAndUpdate(
      {
        _id: reservedSlot._id,
        status: "Reserved",
        reservedByPatientId: patientId,
      },
      {
        $set: {
          status: "Available",
          reservedByPatientId: null,
          reservationExpiresAt: null,
        },
      },
    );

    throw error;
  }
};

const releaseExpiredReservations = async () => {
  const now = new Date();

  const expiredReservations = await BookingReservation.find({
    status: "Pending",
    expiresAt: { $lte: now },
  }).select("_id availabilityId patientId");

  for (const reservation of expiredReservations) {
    // Only one process can expire this reservation.
    const expired = await BookingReservation.findOneAndUpdate(
      {
        _id: reservation._id,
        status: "Pending",
        expiresAt: { $lte: now },
      },
      {
        $set: { status: "Expired" },
      },
      { new: true },
    );

    if (!expired) continue;

    await Availability.findOneAndUpdate(
      {
        _id: reservation.availabilityId,
        status: "Reserved",
        reservedByPatientId: reservation.patientId,
        reservationExpiresAt: { $lte: now },
      },
      {
        $set: {
          status: "Available",
          reservedByPatientId: null,
          reservationExpiresAt: null,
        },
      },
    );
  }

  return expiredReservations.length;
};

const getMyAppointments = async (userId, role) => {
  const filter =
    role === "Patient" ? { patientId: userId } : { doctorId: userId };

  const appointments = await Appointment.find(filter)
    .populate("patientId", "name email")
    .populate("doctorId", "name email")
    .populate("availabilityId", "startTime endTime")
    .sort({ createdAt: -1 });

  // Only doctors need prescription information.
  if (role !== "Doctor") {
    return appointments;
  }

  // Find prescriptions belonging to these appointments.
  const prescriptions = await Prescription.find({
    appointmentId: { $in: appointments.map((appointment) => appointment._id) },
  })
    .select("appointmentId")
    .lean();

  const prescriptionAppointmentIds = new Set(
    prescriptions.map((prescription) => prescription.appointmentId.toString()),
  );

  // Attach a hasPrescription flag to every appointment.
  return appointments.map((appointment) => ({
    ...appointment.toObject(),
    hasPrescription: prescriptionAppointmentIds.has(appointment._id.toString()),
  }));
};

const updateAppointmentStatus = async (doctorId, appointmentId, newStatus) => {
  if (!["Completed", "No-show"].includes(newStatus)) {
    const error = new Error("Invalid appointment status");
    error.statusCode = 400;
    throw error;
  }

  const appointment = await Appointment.findOne({
    _id: appointmentId,
    doctorId,
    status: "Confirmed",
  });

  if (!appointment) {
    const error = new Error("Appointment not found or already updated");
    error.statusCode = 404;
    throw error;
  }

  // Find the appointment's actual scheduled time.
  const availability = await Availability.findById(appointment.availabilityId);

  if (!availability) {
    const error = new Error("Appointment availability not found");
    error.statusCode = 404;
    throw error;
  }

  const now = new Date();

  if (now < availability.endTime) {
    const error = new Error(
      "You can update an appointment only after its scheduled end time",
    );
    error.statusCode = 400;
    throw error;
  }

  appointment.status = newStatus;
  await appointment.save();

  return appointment;
};

const cancelAppointment = async (patientId, appointmentId) => {
  const appointment = await Appointment.findOneAndUpdate(
    {
      _id: appointmentId,
      patientId,
      status: "Confirmed",
    },
    {
      $set: { status: "Cancelled" },
    },
    { new: true },
  );

  if (!appointment) {
    const error = new Error("Appointment not found or cannot be cancelled");
    error.statusCode = 404;
    throw error;
  }

  await Availability.findOneAndUpdate(
    {
      _id: appointment.availabilityId,
      status: "Booked",
      startTime: { $gt: new Date() },
    },
    {
      $set: {
        status: "Available",
        reservedByPatientId: null,
        reservationExpiresAt: null,
      },
    },
  );

  return appointment;
};

const cancelAppointmentByProvider = async (
  appointmentId,
  doctorId = null,
  reason,
) => {
  if (!["DOCTOR_CANCELLED", "HOSPITAL_CANCELLED"].includes(reason)) {
    const error = new Error("Invalid cancellation reason");
    error.statusCode = 400;
    throw error;
  }

  const filter = {
    _id: appointmentId,
    status: "Confirmed",
  };

  // When a doctor cancels, they can only cancel their own appointment.
  if (doctorId) {
    filter.doctorId = doctorId;
  }

  const appointment = await Appointment.findOne(filter);

  if (!appointment) {
    const error = new Error("Appointment not found or already updated");
    error.statusCode = 404;
    throw error;
  }

  const reservation = await BookingReservation.findOne({
    patientId: appointment.patientId,
    availabilityId: appointment.availabilityId,
    status: "Paid",
  });

  if (!reservation || !reservation.gatewayPaymentId) {
    const error = new Error("Paid booking reservation not found");
    error.statusCode = 409;
    throw error;
  }

  // Create the refund request before changing the appointment.
  // The unique reservation ID prevents duplicate refund records.
  await Refund.updateOne(
    { bookingReservationId: reservation._id },
    {
      $setOnInsert: {
        bookingReservationId: reservation._id,
        patientId: reservation.patientId,
        amount: reservation.amount,
        currency: reservation.currency,
        reason,
        status: "Pending",
      },
    },
    { upsert: true },
  );

  const updatedReservation = await BookingReservation.findOneAndUpdate(
    {
      _id: reservation._id,
      status: "Paid",
    },
    {
      $set: { status: "RefundRequired" },
    },
    { new: true },
  );

  if (!updatedReservation) {
    const error = new Error(
      "Reservation status changed; cancellation needs review",
    );
    error.statusCode = 409;
    throw error;
  }

  const cancelledAppointment = await Appointment.findOneAndUpdate(
    {
      _id: appointmentId,
      status: "Confirmed",
    },
    {
      $set: { status: "Cancelled" },
    },
    { new: true },
  );

  if (!cancelledAppointment) {
    const error = new Error(
      "Appointment cancellation failed; refund needs review",
    );
    error.statusCode = 409;
    throw error;
  }

  await Availability.findOneAndUpdate(
    {
      _id: appointment.availabilityId,
      status: "Booked",
      startTime: { $gt: new Date() },
    },
    {
      $set: {
        status: "Available",
        reservedByPatientId: null,
        reservationExpiresAt: null,
      },
    },
  );

  return cancelledAppointment;
};

module.exports = {
  createBookingReservation,
  releaseExpiredReservations,
  getMyAppointments,
  updateAppointmentStatus,
  cancelAppointment,
  cancelAppointmentByProvider,
};

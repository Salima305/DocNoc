const appointmentService = require("../services/appointmentService");

const bookAppointment = async (req, res, next) => {
  try {
    const result = await appointmentService.createBookingReservation(
      req.user.userId,
      req.body.availabilityId,
    );

    return res.status(201).json({
      success: true,
      message: "Slot reserved. Complete payment within 7 minutes.",
      data: {
        reservationId: result.reservation._id,
        availabilityId: result.reservation.availabilityId,
        amount: result.reservation.amount,
        currency: result.reservation.currency,
        paymentStatus: result.reservation.status,
        expiresAt: result.reservation.expiresAt,
      },
    });
  } catch (error) {
    next(error);
  }
};

const getMyAppointments = async (req, res, next) => {
  try {
    const appointments = await appointmentService.getMyAppointments(
      req.user.userId,
      req.user.role,
    );

    return res.status(200).json({
      success: true,
      message: "Appointments retrieved successfully",
      data: appointments,
    });
  } catch (error) {
    next(error);
  }
};

const updateAppointmentStatus = async (req, res, next) => {
  try {
    const appointment = await appointmentService.updateAppointmentStatus(
      req.user.userId,
      req.params.appointmentId,
      req.body.status,
    );

    return res.status(200).json({
      success: true,
      message: "Appointment status updated successfully",
      data: appointment,
    });
  } catch (error) {
    next(error);
  }
};

const cancelAppointment = async (req, res, next) => {
  try {
    const appointment = await appointmentService.cancelAppointment(
      req.user.userId,
      req.params.appointmentId,
    );

    return res.status(200).json({
      success: true,
      message: "Appointment cancelled successfully",
      data: appointment,
    });
  } catch (error) {
    next(error);
  }
};

const cancelAppointmentByDoctor = async (req, res, next) => {
  try {
    const appointment = await appointmentService.cancelAppointmentByProvider(
      req.params.appointmentId,
      req.user.userId,
      "DOCTOR_CANCELLED",
    );

    return res.status(200).json({
      success: true,
      message: "Appointment cancelled. Full refund request created.",
      data: appointment,
    });
  } catch (error) {
    next(error);
  }
};

const cancelAppointmentByAdmin = async (req, res, next) => {
  try {
    const appointment = await appointmentService.cancelAppointmentByProvider(
      req.params.appointmentId,
      null,
      "HOSPITAL_CANCELLED",
    );

    return res.status(200).json({
      success: true,
      message: "Hospital cancellation recorded. Full refund request created.",
      data: appointment,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  bookAppointment,
  getMyAppointments,
  updateAppointmentStatus,
  cancelAppointment,
  cancelAppointmentByDoctor,
  cancelAppointmentByAdmin,
};

const Appointment = require("../models/Appointment");
const Review = require("../models/Review");

// Patient submits a review for a completed appointment.
const createReview = async (patientId, appointmentId, reviewData) => {
  const appointment = await Appointment.findOne({
    _id: appointmentId,
    patientId,
    status: "Completed",
  });

  if (!appointment) {
    const error = new Error(
      "Completed appointment not found or you are not authorized",
    );
    error.statusCode = 404;
    throw error;
  }

  const existingReview = await Review.findOne({ appointmentId });

  if (existingReview) {
    const error = new Error("You have already reviewed this appointment");
    error.statusCode = 409;
    throw error;
  }

  const review = await Review.create({
    appointmentId: appointment._id,
    patientId: appointment.patientId,
    doctorId: appointment.doctorId,
    rating: reviewData.rating,
    comment: reviewData.comment || "",
  });

  return review;
};

// Retrieve reviews submitted by the logged-in patient.
const getMyReviews = async (patientId) => {
  return Review.find({ patientId })
    .populate("doctorId", "name email")
    .populate("appointmentId", "status")
    .sort({ createdAt: -1 });
};

// Retrieve reviews received by a doctor.
const getDoctorReviews = async (doctorId) => {
  return Review.find({ doctorId })
    .populate("patientId", "name")
    .sort({ createdAt: -1 });
};

module.exports = {
  createReview,
  getMyReviews,
  getDoctorReviews,
};

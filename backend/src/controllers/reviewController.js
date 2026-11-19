const reviewService = require("../services/reviewService");

const createReview = async (req, res, next) => {
  try {
    const review = await reviewService.createReview(
      req.user.userId,
      req.params.appointmentId,
      req.body,
    );

    return res.status(201).json({
      success: true,
      message: "Review submitted successfully",
      data: review,
    });
  } catch (error) {
    if (error.code === 11000) {
      error.statusCode = 409;
      error.message = "You have already reviewed this appointment";
    }

    next(error);
  }
};

const getMyReviews = async (req, res, next) => {
  try {
    const reviews = await reviewService.getMyReviews(req.user.userId);

    return res.status(200).json({
      success: true,
      message: "Your reviews retrieved successfully",
      data: reviews,
    });
  } catch (error) {
    next(error);
  }
};

// Retrieve reviews received by the logged-in doctor.
const getMyDoctorReviews = async (req, res, next) => {
  try {
    const reviews = await reviewService.getDoctorReviews(req.user.userId);

    return res.status(200).json({
      success: true,
      message: "Your received reviews retrieved successfully",
      data: reviews,
    });
  } catch (error) {
    next(error);
  }
};

const getDoctorReviews = async (req, res, next) => {
  try {
    const reviews = await reviewService.getDoctorReviews(req.params.doctorId);

    return res.status(200).json({
      success: true,
      message: "Doctor reviews retrieved successfully",
      data: reviews,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createReview,
  getMyReviews,
  getDoctorReviews,
  getMyDoctorReviews,
};

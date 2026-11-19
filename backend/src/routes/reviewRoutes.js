const express = require("express");

const { authenticate, authorize } = require("../middleware/authMiddleware");
const reviewController = require("../controllers/reviewController");

const router = express.Router();

// Patient submits a review for a completed appointment.
router.post(
  "/:appointmentId",
  authenticate,
  authorize("Patient"),
  reviewController.createReview,
);

// Retrieve reviews submitted by the logged-in patient.
router.get(
  "/my",
  authenticate,
  authorize("Patient"),
  reviewController.getMyReviews,
);

// Retrieve reviews received by the logged-in doctor.
router.get(
  "/doctor/my",
  authenticate,
  authorize("Doctor"),
  reviewController.getMyDoctorReviews,
);

// Retrieve reviews received by a doctor.
router.get(
  "/doctor/:doctorId",
  authenticate,
  authorize("Patient"),
  reviewController.getDoctorReviews,
);

module.exports = router;

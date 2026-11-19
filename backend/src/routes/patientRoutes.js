const express = require("express");
const { authenticate, authorize } = require("../middleware/authMiddleware");
const patientController = require("../controllers/patientController");

const router = express.Router();

// Get the logged-in patient's profile.
router.get(
  "/profile",
  authenticate,
  authorize("Patient"),
  patientController.getMyProfile,
);

// Update the logged-in patient's profile.
router.patch(
  "/profile",
  authenticate,
  authorize("Patient"),
  patientController.updateMyProfile,
);

module.exports = router;

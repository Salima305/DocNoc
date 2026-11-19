const express = require("express");
const { authenticate, authorize } = require("../middleware/authMiddleware");
const doctorController = require("../controllers/doctorController");
const availabilityController = require("../controllers/availabilityController");
const doctorDiscoveryController = require("../controllers/doctorDiscoveryController");
const router = express.Router();

router.patch(
  "/profile",
  authenticate,
  authorize("Doctor"),
  doctorController.updateProfile,
);

router.get(
  "/profile",
  authenticate,
  authorize("Doctor"),
  doctorController.getMyProfile,
);

router.patch(
  "/profile/approved",
  authenticate,
  authorize("Doctor"),
  doctorController.updateApprovedProfile,
);

router.post(
  "/availability/generate",
  authenticate,
  authorize("Doctor"),
  availabilityController.generateAvailability,
);

router.get("/", doctorDiscoveryController.getApprovedDoctors);

router.get("/:doctorId/availability", availabilityController.getAvailableSlots);

module.exports = router;

const express = require("express");
const { authenticate, authorize } = require("../middleware/authMiddleware");
const prescriptionController = require("../controllers/prescriptionController");

const router = express.Router();

// Doctor creates a prescription.
router.post(
  "/:appointmentId",
  authenticate,
  authorize("Doctor"),
  prescriptionController.createPrescription,
);

// Patient retrieves all their prescriptions.
router.get(
  "/my",
  authenticate,
  authorize("Patient"),
  prescriptionController.getMyPrescriptions,
);

// Doctor retrieves a prescription belonging to their appointment.
router.get(
  "/appointment/:appointmentId",
  authenticate,
  authorize("Doctor"),
  prescriptionController.getPrescriptionByAppointment,
);

// Patient retrieves one of their prescriptions.
router.get(
  "/:prescriptionId",
  authenticate,
  authorize("Patient"),
  prescriptionController.getPrescriptionById,
);

module.exports = router;

const express = require("express");
const { authenticate, authorize } = require("../middleware/authMiddleware");
const appointmentController = require("../controllers/appointmentController");

const router = express.Router();

router.post(
  "/book",
  authenticate,
  authorize("Patient"),
  appointmentController.bookAppointment,
);

router.get(
  "/my",
  authenticate,
  authorize("Patient", "Doctor"),
  appointmentController.getMyAppointments,
);

router.patch(
  "/:appointmentId/status",
  authenticate,
  authorize("Doctor"),
  appointmentController.updateAppointmentStatus,
);

router.patch(
  "/:appointmentId/cancel",
  authenticate,
  authorize("Patient"),
  appointmentController.cancelAppointment,
);

router.patch(
  "/:appointmentId/cancel-by-doctor",
  authenticate,
  authorize("Doctor"),
  appointmentController.cancelAppointmentByDoctor,
);

module.exports = router;

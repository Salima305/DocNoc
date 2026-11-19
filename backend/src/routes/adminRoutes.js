const express = require("express");

const { authenticate, authorize } = require("../middleware/authMiddleware");

const adminController = require("../controllers/adminController");
const specialtyController = require("../controllers/specialtyController");
const refundController = require("../controllers/refundController");
const appointmentController = require("../controllers/appointmentController");

const router = express.Router();

router.use(authenticate, authorize("Admin"));

router.get("/doctors/pending", adminController.getPendingDoctors);

router.patch("/doctors/:doctorId/approve", adminController.approveDoctor);

router.patch("/doctors/:doctorId/reject", adminController.rejectDoctor);
// Admin-managed specialties
router.get("/specialties", specialtyController.getAllSpecialties);

router.post("/specialties", specialtyController.createSpecialty);

router.patch("/specialties/:specialtyId", specialtyController.updateSpecialty);

router.patch(
  "/specialties/:specialtyId/status",
  specialtyController.updateSpecialtyStatus,
);

// Admin-managed refunds
router.get("/refunds", refundController.getRefunds);

router.post("/refunds/:refundId/process", refundController.processRefund);

router.patch(
  "/appointments/:appointmentId/cancel",
  appointmentController.cancelAppointmentByAdmin,
);

module.exports = router;

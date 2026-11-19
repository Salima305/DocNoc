const express = require("express");
const { authenticate, authorize } = require("../middleware/authMiddleware");
const paymentController = require("../controllers/paymentController");

const router = express.Router();

router.use(authenticate, authorize("Patient"));

router.post("/:reservationId/order", paymentController.createOrder);

router.post("/verify", paymentController.verifyPayment);

module.exports = router;

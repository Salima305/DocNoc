const paymentService = require("../services/paymentService");

const createOrder = async (req, res, next) => {
  try {
    const result = await paymentService.createPaymentOrder(
      req.user.userId,
      req.params.reservationId,
    );

    return res.status(201).json({
      success: true,
      message: "Payment order created successfully",
      data: result,
    });
  } catch (error) {
    next(error);
  }
};

const verifyPayment = async (req, res, next) => {
  try {
    const appointment = await paymentService.verifyPayment({
      patientId: req.user.userId,
      reservationId: req.body.reservationId,
      razorpayOrderId: req.body.razorpayOrderId,
      razorpayPaymentId: req.body.razorpayPaymentId,
      razorpaySignature: req.body.razorpaySignature,
    });

    return res.status(200).json({
      success: true,
      message: "Payment verified and appointment confirmed",
      data: appointment,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createOrder,
  verifyPayment,
};

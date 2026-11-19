const refundService = require("../services/refundService");

const getRefunds = async (req, res, next) => {
  try {
    const refunds = await refundService.getRefunds();

    return res.status(200).json({
      success: true,
      data: refunds,
    });
  } catch (error) {
    next(error);
  }
};

const processRefund = async (req, res, next) => {
  try {
    const refund = await refundService.processRefund(req.params.refundId);

    return res.status(200).json({
      success: true,
      message: "Refund processed successfully",
      data: refund,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getRefunds,
  processRefund,
};

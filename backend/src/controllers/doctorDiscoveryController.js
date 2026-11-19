const doctorService = require("../services/doctorService");

const getApprovedDoctors = async (req, res, next) => {
  try {
    const doctors = await doctorService.getApprovedDoctors();

    return res.status(200).json({
      success: true,
      message: "Approved doctors retrieved successfully",
      data: doctors,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = { getApprovedDoctors };

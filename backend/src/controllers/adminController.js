const adminService = require("../services/adminService");

const getPendingDoctors = async (req, res, next) => {
  try {
    const doctors = await adminService.getPendingDoctors();

    return res.status(200).json({
      success: true,
      data: doctors,
    });
  } catch (error) {
    next(error);
  }
};

const approveDoctor = async (req, res, next) => {
  try {
    const doctor = await adminService.approveDoctor(req.params.doctorId);

    return res.status(200).json({
      success: true,
      message: "Doctor approved successfully",
      data: doctor,
    });
  } catch (error) {
    next(error);
  }
};

const rejectDoctor = async (req, res, next) => {
  try {
    const doctor = await adminService.rejectDoctor(
      req.params.doctorId,
      req.body.reason,
    );

    return res.status(200).json({
      success: true,
      message: "Doctor rejected",
      data: doctor,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getPendingDoctors,
  approveDoctor,
  rejectDoctor,
};

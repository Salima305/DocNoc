const patientService = require("../services/patientService");

// GET /api/patients/profile
const getMyProfile = async (req, res, next) => {
  try {
    const profile = await patientService.getMyProfile(req.user.userId);

    return res.status(200).json({
      success: true,
      message: "Patient profile retrieved successfully",
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/patients/profile
const updateMyProfile = async (req, res, next) => {
  try {
    const profile = await patientService.updateMyProfile(
      req.user.userId,
      req.body,
    );

    return res.status(200).json({
      success: true,
      message: "Patient profile updated successfully",
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getMyProfile,
  updateMyProfile,
};

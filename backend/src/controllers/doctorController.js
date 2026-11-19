const doctorService = require("../services/doctorService");

const updateProfile = async (req, res, next) => {
  try {
    const profile = await doctorService.updateDoctorProfile(
      req.user.userId,
      req.body,
    );

    return res.status(200).json({
      success: true,
      message: "Profile updated and submitted for verification",
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

const getMyProfile = async (req, res, next) => {
  try {
    const profile = await doctorService.getMyDoctorProfile(req.user.userId);

    return res.status(200).json({
      success: true,
      message: "Doctor profile retrieved successfully",
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

const updateApprovedProfile = async (req, res, next) => {
  try {
    const profile = await doctorService.updateApprovedDoctorProfile(
      req.user.userId,
      req.body,
    );

    return res.status(200).json({
      success: true,
      message: "Approved doctor profile updated successfully",
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = { updateProfile, getMyProfile, updateApprovedProfile };

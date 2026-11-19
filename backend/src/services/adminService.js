const DoctorProfile = require("../models/DoctorProfile");

const getPendingDoctors = async () => {
  return DoctorProfile.find({ verificationStatus: "Pending" })
    .populate("userId", "name email")
    .sort({ createdAt: 1 });
};

const approveDoctor = async (doctorId) => {
  const profile = await DoctorProfile.findById(doctorId);

  if (!profile) {
    throw new Error("Doctor profile not found");
  }

  profile.verificationStatus = "Approved";
  profile.rejectionReason = null;

  await profile.save();

  return profile;
};

const rejectDoctor = async (doctorId, reason) => {
  const profile = await DoctorProfile.findById(doctorId);

  if (!profile) {
    throw new Error("Doctor profile not found");
  }

  profile.verificationStatus = "Rejected";
  profile.rejectionReason = reason;

  await profile.save();

  return profile;
};

module.exports = {
  getPendingDoctors,
  approveDoctor,
  rejectDoctor,
};

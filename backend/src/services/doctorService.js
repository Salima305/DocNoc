const DoctorProfile = require("../models/DoctorProfile");
const Specialty = require("../models/Specialty");

const updateDoctorProfile = async (userId, updates) => {
  const profile = await DoctorProfile.findOne({ userId });

  if (!profile) {
    const error = new Error("Doctor profile not found");
    error.statusCode = 404;
    throw error;
  }

  if (profile.verificationStatus === "Approved") {
    const error = new Error("Approved doctor cannot resubmit for verification");
    error.statusCode = 400;
    throw error;
  }

  if (updates.specialtyId) {
    const specialty = await Specialty.findOne({
      _id: updates.specialtyId,
      isActive: true,
    });

    if (!specialty) {
      const error = new Error("Invalid or inactive specialty");
      error.statusCode = 400;
      throw error;
    }

    profile.specialtyId = specialty._id;
    profile.specialty = specialty.name;
  }

  profile.qualification = updates.qualification ?? profile.qualification;

  profile.medicalLicenseNumber =
    updates.medicalLicenseNumber ?? profile.medicalLicenseNumber;

  profile.experienceYears = updates.experienceYears ?? profile.experienceYears;

  profile.clinicName = updates.clinicName ?? profile.clinicName;

  profile.clinicAddress = updates.clinicAddress ?? profile.clinicAddress;

  profile.consultationFee = updates.consultationFee ?? profile.consultationFee;

  profile.bio = updates.bio ?? profile.bio;

  profile.verificationStatus = "Pending";
  profile.rejectionReason = null;

  await profile.save();

  return profile;
};

const getMyDoctorProfile = async (userId) => {
  const profile = await DoctorProfile.findOne({ userId });

  if (!profile) {
    const error = new Error("Doctor profile not found");
    error.statusCode = 404;
    throw error;
  }

  return profile;
};

const updateApprovedDoctorProfile = async (userId, updates) => {
  const allowedFields = [
    "clinicName",
    "clinicAddress",
    "consultationFee",
    "bio",
  ];

  // Reject fields that are not allowed in this update.
  const receivedFields = Object.keys(updates);

  const invalidFields = receivedFields.filter(
    (field) => !allowedFields.includes(field),
  );

  if (invalidFields.length > 0) {
    const error = new Error(
      `These fields cannot be updated here: ${invalidFields.join(", ")}`,
    );
    error.statusCode = 400;
    throw error;
  }

  const profile = await DoctorProfile.findOne({ userId });

  if (!profile) {
    const error = new Error("Doctor profile not found");
    error.statusCode = 404;
    throw error;
  }

  if (profile.verificationStatus !== "Approved") {
    const error = new Error(
      "Only approved doctors can use this profile update",
    );
    error.statusCode = 403;
    throw error;
  }

  // Validate editable text fields.
  const textFields = ["clinicName", "clinicAddress", "bio"];

  for (const field of textFields) {
    if (updates[field] !== undefined) {
      if (typeof updates[field] !== "string") {
        const error = new Error(`${field} must be a string`);
        error.statusCode = 400;
        throw error;
      }

      profile[field] = updates[field].trim();
    }
  }

  // Validate consultation fee.
  if (updates.consultationFee !== undefined) {
    const fee = updates.consultationFee;

    if (typeof fee !== "number" || !Number.isFinite(fee) || fee < 0) {
      const error = new Error(
        "Consultation fee must be a valid non-negative number",
      );
      error.statusCode = 400;
      throw error;
    }

    profile.consultationFee = fee;
  }

  // Do not modify verificationStatus or rejectionReason.
  await profile.save();

  return profile;
};

const getApprovedDoctors = async () => {
  return DoctorProfile.find({
    verificationStatus: "Approved",
  })
    .select(
      "userId specialtyId specialty qualification experienceYears clinicName clinicAddress consultationFee appointmentDurationMinutes bio",
    )
    .populate("userId", "name")
    .populate("specialtyId", "name")
    .sort({ createdAt: -1 });
};

module.exports = {
  updateDoctorProfile,
  getApprovedDoctors,
  getMyDoctorProfile,
  updateApprovedDoctorProfile,
};

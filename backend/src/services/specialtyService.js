const Specialty = require("../models/Specialty");

// Public: return only active specialties.
const getActiveSpecialties = async () => {
  return Specialty.find({ isActive: true }).sort({
    name: 1,
  });
};

// Admin: return both active and inactive specialties.
const getAllSpecialties = async () => {
  return Specialty.find().sort({
    name: 1,
  });
};

const createSpecialty = async (name) => {
  const normalizedName = name.trim();

  if (!normalizedName) {
    const error = new Error("Specialty name is required");
    error.statusCode = 400;
    throw error;
  }

  return Specialty.create({
    name: normalizedName,
  });
};

const updateSpecialty = async (specialtyId, name) => {
  const specialty = await Specialty.findByIdAndUpdate(
    specialtyId,
    { $set: { name: name.trim() } },
    { new: true, runValidators: true },
  );

  if (!specialty) {
    const error = new Error("Specialty not found");
    error.statusCode = 404;
    throw error;
  }

  return specialty;
};

const updateSpecialtyStatus = async (specialtyId, isActive) => {
  const specialty = await Specialty.findByIdAndUpdate(
    specialtyId,
    { $set: { isActive } },
    { new: true },
  );

  if (!specialty) {
    const error = new Error("Specialty not found");
    error.statusCode = 404;
    throw error;
  }

  return specialty;
};

module.exports = {
  getActiveSpecialties,
  getAllSpecialties,
  createSpecialty,
  updateSpecialty,
  updateSpecialtyStatus,
};

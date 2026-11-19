const specialtyService = require("../services/specialtyService");

// Public: fetch active specialties.
const getActiveSpecialties = async (req, res, next) => {
  try {
    const specialties = await specialtyService.getActiveSpecialties();

    return res.status(200).json({
      success: true,
      data: specialties,
    });
  } catch (error) {
    next(error);
  }
};

// Admin: fetch all specialties, including inactive ones.
const getAllSpecialties = async (req, res, next) => {
  try {
    const specialties = await specialtyService.getAllSpecialties();

    return res.status(200).json({
      success: true,
      data: specialties,
    });
  } catch (error) {
    next(error);
  }
};

const createSpecialty = async (req, res, next) => {
  try {
    const specialty = await specialtyService.createSpecialty(req.body.name);

    return res.status(201).json({
      success: true,
      message: "Specialty created successfully",
      data: specialty,
    });
  } catch (error) {
    next(error);
  }
};

const updateSpecialty = async (req, res, next) => {
  try {
    const specialty = await specialtyService.updateSpecialty(
      req.params.specialtyId,
      req.body.name,
    );

    return res.status(200).json({
      success: true,
      message: "Specialty updated successfully",
      data: specialty,
    });
  } catch (error) {
    next(error);
  }
};

const updateSpecialtyStatus = async (req, res, next) => {
  try {
    const specialty = await specialtyService.updateSpecialtyStatus(
      req.params.specialtyId,
      req.body.isActive,
    );

    return res.status(200).json({
      success: true,
      data: specialty,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getActiveSpecialties,
  getAllSpecialties,
  createSpecialty,
  updateSpecialty,
  updateSpecialtyStatus,
};

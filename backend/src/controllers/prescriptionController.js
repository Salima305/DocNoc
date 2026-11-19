const prescriptionService = require("../services/prescriptionService");

const createPrescription = async (req, res, next) => {
  try {
    const prescription = await prescriptionService.createPrescription(
      req.user.userId,
      req.params.appointmentId,
      req.body,
    );

    return res.status(201).json({
      success: true,
      message: "Prescription created successfully",
      data: prescription,
    });
  } catch (error) {
    // MongoDB duplicate-key error.
    if (error.code === 11000) {
      return res.status(409).json({
        success: false,
        message: "A prescription already exists for this appointment",
      });
    }

    next(error);
  }
};

const getMyPrescriptions = async (req, res, next) => {
  try {
    const prescriptions = await prescriptionService.getMyPrescriptions(
      req.user.userId,
    );

    return res.status(200).json({
      success: true,
      message: "Prescriptions retrieved successfully",
      data: prescriptions,
    });
  } catch (error) {
    next(error);
  }
};

const getPrescriptionById = async (req, res, next) => {
  try {
    const prescription = await prescriptionService.getPrescriptionById(
      req.user.userId,
      req.params.prescriptionId,
    );

    return res.status(200).json({
      success: true,
      message: "Prescription retrieved successfully",
      data: prescription,
    });
  } catch (error) {
    next(error);
  }
};

const getPrescriptionByAppointment = async (req, res, next) => {
  try {
    const prescription = await prescriptionService.getPrescriptionByAppointment(
      req.user.userId,
      req.params.appointmentId,
    );

    return res.status(200).json({
      success: true,
      message: "Prescription retrieved successfully",
      data: prescription,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createPrescription,
  getMyPrescriptions,
  getPrescriptionById,
  getPrescriptionByAppointment,
};

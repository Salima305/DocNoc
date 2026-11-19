const Appointment = require("../models/Appointment");
const Prescription = require("../models/Prescription");

// Doctor creates a prescription for a completed appointment.
const createPrescription = async (
  doctorId,
  appointmentId,
  prescriptionData,
) => {
  // 1. Verify that this appointment belongs to the logged-in doctor.
  const appointment = await Appointment.findOne({
    _id: appointmentId,
    doctorId,
    status: "Completed",
  });

  if (!appointment) {
    const error = new Error(
      "Completed appointment not found or you are not authorized",
    );
    error.statusCode = 404;
    throw error;
  }

  // 2. Prevent more than one prescription per appointment.
  const existingPrescription = await Prescription.findOne({
    appointmentId,
  });

  if (existingPrescription) {
    const error = new Error(
      "A prescription already exists for this appointment",
    );
    error.statusCode = 409;
    throw error;
  }

  // 3. Create the prescription using verified appointment details.
  const prescription = await Prescription.create({
    appointmentId: appointment._id,
    doctorId: appointment.doctorId,
    patientId: appointment.patientId,
    diagnosis: prescriptionData.diagnosis,
    medicines: prescriptionData.medicines,
    instructions: prescriptionData.instructions || "",
  });

  return prescription;
};

const getMyPrescriptions = async (patientId) => {
  return Prescription.find({ patientId })
    .populate("doctorId", "name email")
    .populate("appointmentId", "status paymentStatus")
    .sort({ createdAt: -1 });
};

const getPrescriptionByAppointment = async (doctorId, appointmentId) => {
  const prescription = await Prescription.findOne({
    appointmentId,
    doctorId,
  })
    .populate("patientId", "name email")
    .populate("doctorId", "name email")
    .populate("appointmentId", "status paymentStatus");

  if (!prescription) {
    const error = new Error("Prescription not found for this appointment");
    error.statusCode = 404;
    throw error;
  }

  return prescription;
};

const getPrescriptionById = async (patientId, prescriptionId) => {
  const prescription = await Prescription.findOne({
    _id: prescriptionId,
    patientId,
  })
    .populate("doctorId", "name email")
    .populate("appointmentId", "status paymentStatus");

  if (!prescription) {
    const error = new Error("Prescription not found");
    error.statusCode = 404;
    throw error;
  }

  return prescription;
};

module.exports = {
  createPrescription,
  getMyPrescriptions,
  getPrescriptionById,
  getPrescriptionByAppointment,
};

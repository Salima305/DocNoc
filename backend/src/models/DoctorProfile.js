const mongoose = require("mongoose");

const doctorProfileSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      unique: true,
    },

    specialtyId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Specialty",
      default: null,
    },

    specialty: {
      type: String,
      required: true,
      trim: true,
    },

    qualification: {
      type: String,
      required: true,
      trim: true,
    },

    medicalLicenseNumber: {
      type: String,
      required: true,
      trim: true,
    },

    experienceYears: {
      type: Number,
      default: 0,
      min: 0,
    },

    clinicName: {
      type: String,
      trim: true,
      default: "",
    },

    clinicAddress: {
      type: String,
      trim: true,
      default: "",
    },

    consultationFee: {
      type: Number,
      required: true,
      min: 0,
    },

    appointmentDurationMinutes: {
      type: Number,
      default: 15,
      min: 5,
      enum: [15, 20, 30, 45, 60],
    },

    bio: {
      type: String,
      trim: true,
      default: "",
    },

    verificationStatus: {
      type: String,
      enum: ["Pending", "Approved", "Rejected"],
      default: "Pending",
    },

    rejectionReason: {
      type: String,
      default: null,
      trim: true,
    },
  },
  { timestamps: true },
);

module.exports = mongoose.model("DoctorProfile", doctorProfileSchema);

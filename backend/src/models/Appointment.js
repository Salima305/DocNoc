const mongoose = require("mongoose");

const appointmentSchema = new mongoose.Schema(
  {
    patientId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },

    doctorId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },

    availabilityId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Availability",
      required: true,
    },

    status: {
      type: String,
      enum: ["Confirmed", "Completed", "Cancelled", "No-show"],
      default: "Confirmed",
      required: true,
    },

    paymentStatus: {
      type: String,
      enum: ["Pending", "Paid", "Failed", "Refunded"],
      default: "Paid",
      required: true,
    },

    consultationFee: {
      type: Number,
      required: true,
      min: 0,
    },
  },
  { timestamps: true },
);

// Only one confirmed appointment per availability slot.
appointmentSchema.index(
  { availabilityId: 1 },
  {
    unique: true,
    partialFilterExpression: { status: "Confirmed" },
    name: "unique_confirmed_appointment_per_slot",
  },
);

module.exports = mongoose.model("Appointment", appointmentSchema);

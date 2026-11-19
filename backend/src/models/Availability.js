const mongoose = require("mongoose");

const availabilitySchema = new mongoose.Schema(
  {
    doctorId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },

    startTime: {
      type: Date,
      required: true,
    },

    endTime: {
      type: Date,
      required: true,
    },

    status: {
      type: String,
      enum: ["Available", "Reserved", "Booked", "Blocked"],
      default: "Available",
      required: true,
    },

    reservedByPatientId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      default: null,
    },

    reservationExpiresAt: {
      type: Date,
      default: null,
    },
  },
  { timestamps: true },
);

availabilitySchema.index({ doctorId: 1, startTime: 1 }, { unique: true });

availabilitySchema.index({
  status: 1,
  reservationExpiresAt: 1,
});

module.exports = mongoose.model("Availability", availabilitySchema);

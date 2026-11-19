const mongoose = require("mongoose");

const refundSchema = new mongoose.Schema(
  {
    bookingReservationId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "BookingReservation",
      required: true,
      unique: true,
    },

    patientId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },

    amount: {
      type: Number,
      required: true,
      min: 0,
    },

    currency: {
      type: String,
      default: "INR",
      required: true,
    },

    reason: {
      type: String,
      enum: [
        "DOCTOR_CANCELLED",
        "HOSPITAL_CANCELLED",
        "APPOINTMENT_CONFIRMATION_FAILED",
      ],
      required: true,
    },

    status: {
      type: String,
      enum: ["Pending", "Processing", "Processed", "Failed"],
      default: "Pending",
      required: true,
    },

    gatewayRefundId: {
      type: String,
      default: null,
    },

    processedAt: {
      type: Date,
      default: null,
    },
  },
  { timestamps: true },
);

module.exports = mongoose.model("Refund", refundSchema);

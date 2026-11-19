const mongoose = require("mongoose");

const emailOTPSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
      index: true,
    },

    email: {
      type: String,
      required: true,
      lowercase: true,
      trim: true,
      index: true,
    },

    purpose: {
      type: String,
      enum: ["password_reset"],
      required: true,
    },

    otpHash: {
      type: String,
      required: true,
      select: false,
    },

    expiresAt: {
      type: Date,
      required: true,
    },

    attempts: {
      type: Number,
      default: 0,
      min: 0,
    },

    maxAttempts: {
      type: Number,
      default: 5,
    },

    consumedAt: {
      type: Date,
      default: null,
    },
  },
  {
    timestamps: true,
  },
);

// MongoDB automatically deletes expired OTP records.
emailOTPSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

// Helps retrieve the latest OTP for an email and purpose.
emailOTPSchema.index({
  email: 1,
  purpose: 1,
  createdAt: -1,
});

module.exports = mongoose.model("EmailOTP", emailOTPSchema);

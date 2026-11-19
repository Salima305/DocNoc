const mongoose = require("mongoose");

const userSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: true,
      trim: true,
    },

    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
    },

    phoneNumber: {
      type: String,
      trim: true,
      default: null,
    },

    // Optional for users who register using Google only.
    passwordHash: {
      type: String,
      select: false,
    },

    // Google's verified, stable user identifier.
    // Sparse unique index allows users without a Google account.
    googleId: {
      type: String,
      unique: true,
      sparse: true,
    },

    role: {
      type: String,
      enum: ["Patient", "Doctor", "Admin"],
      required: true,
    },

    accountStatus: {
      type: String,
      enum: ["Active", "Blocked"],
      default: "Active",
    },

    emailVerified: {
      type: Boolean,
      default: false,
    },
  },
  {
    timestamps: true,
  },
);

module.exports = mongoose.model("User", userSchema);

const mongoose = require("mongoose");
const crypto = require("crypto");
const { promisify } = require("util");
const bcrypt = require("bcryptjs");

const User = require("../models/User");
const EmailOTP = require("../models/EmailOTP");
const RefreshToken = require("../models/RefreshToken");

const { sendOtpEmail } = require("./emailService");

const scryptAsync = promisify(crypto.scrypt);

const OTP_EXPIRY_MINUTES = 5;
const MAX_OTP_ATTEMPTS = 5;

// Creates a salted hash so a database leak does not
// expose easily guessable six-digit OTP values.
const hashOtp = async (otp) => {
  const salt = crypto.randomBytes(16).toString("hex");

  const hash = await scryptAsync(otp, salt, 64);

  return `${salt}:${hash.toString("hex")}`;
};

const verifyOtpHash = async (otp, storedHash) => {
  const [salt, hash] = storedHash.split(":");

  if (!salt || !hash) {
    return false;
  }

  const storedBuffer = Buffer.from(hash, "hex");
  const suppliedBuffer = await scryptAsync(otp, salt, 64);

  return (
    storedBuffer.length === suppliedBuffer.length &&
    crypto.timingSafeEqual(storedBuffer, suppliedBuffer)
  );
};

// STEP 1: Request password reset OTP
const requestPasswordReset = async (email) => {
  const normalizedEmail = email.toLowerCase().trim();

  const user = await User.findOne({
    email: normalizedEmail,
  });

  // Do not reveal whether an account exists.
  const genericResponse = {
    message: "If an account exists, a password reset OTP has been sent.",
  };

  if (!user) {
    console.log("[Forgot Password] Matching account found: false");
    return genericResponse;
  }

  console.log("[Forgot Password] Matching account found: true");

  const otp = crypto.randomInt(100000, 1000000).toString();

  const otpHash = await hashOtp(otp);

  const expiresAt = new Date(Date.now() + OTP_EXPIRY_MINUTES * 60 * 1000);

  // Invalidate previously issued password reset OTPs.
  await EmailOTP.deleteMany({
    userId: user._id,
    purpose: "password_reset",
    consumedAt: null,
  });

  const otpRecord = await EmailOTP.create({
    userId: user._id,
    email: normalizedEmail,
    purpose: "password_reset",
    otpHash,
    expiresAt,
  });

  try {
    console.log("[Forgot Password] Attempting Gmail delivery...");

    const emailInfo = await sendOtpEmail({
      to: normalizedEmail,
      otp,
    });

    console.log(
      "[Forgot Password] SMTP accepted recipient:",
      emailInfo.accepted?.length > 0,
    );
  } catch (error) {
    console.error("[Forgot Password] Email delivery error:", error.message);
    // Do not leave an active OTP if email delivery fails.
    await EmailOTP.deleteOne({
      _id: otpRecord._id,
    });

    throw new Error("Unable to send password reset email");
  }

  return genericResponse;
};

// STEP 2: Verify OTP and reset password
const resetPassword = async ({ email, otp, newPassword }) => {
  const normalizedEmail = email.toLowerCase().trim();

  const now = new Date();

  // Atomically increment attempts to prevent concurrent
  // requests from bypassing the attempt limit.
  const otpRecord = await EmailOTP.findOneAndUpdate(
    {
      email: normalizedEmail,
      purpose: "password_reset",
      consumedAt: null,
      expiresAt: { $gt: now },
      $expr: {
        $lt: ["$attempts", "$maxAttempts"],
      },
    },
    {
      $inc: { attempts: 1 },
    },
    {
      new: true,
      sort: { createdAt: -1 },
    },
  ).select("+otpHash");

  if (!otpRecord) {
    const error = new Error("Invalid or expired OTP");
    error.statusCode = 400;
    throw error;
  }

  const isValidOtp = await verifyOtpHash(otp, otpRecord.otpHash);

  if (!isValidOtp) {
    const error = new Error("Invalid or expired OTP");
    error.statusCode = 400;
    throw error;
  }

  const user = await User.findById(otpRecord.userId);

  if (!user || user.email !== normalizedEmail) {
    const error = new Error("Unable to reset password");
    error.statusCode = 400;
    throw error;
  }

  const passwordHash = await bcrypt.hash(newPassword, 10);

  const session = await mongoose.startSession();

  try {
    await session.withTransaction(async () => {
      // Consume the OTP exactly once.
      const consumedOtp = await EmailOTP.updateOne(
        {
          _id: otpRecord._id,
          consumedAt: null,
          expiresAt: { $gt: new Date() },
        },
        {
          $set: { consumedAt: new Date() },
        },
        { session },
      );

      if (consumedOtp.modifiedCount !== 1) {
        const error = new Error("OTP has already been used");
        error.statusCode = 400;
        throw error;
      }

      // Update the user's password.
      const updatedUser = await User.updateOne(
        { _id: user._id },
        {
          $set: { passwordHash },
        },
        { session },
      );

      if (updatedUser.matchedCount !== 1) {
        throw new Error("Unable to update password");
      }

      // Revoke all existing active refresh tokens.
      await RefreshToken.updateMany(
        {
          userId: user._id,
          revokedAt: null,
        },
        {
          $set: { revokedAt: new Date() },
        },
        { session },
      );
    });
  } finally {
    await session.endSession();
  }

  return {
    message: "Password reset successfully. Please log in again.",
  };
};

module.exports = {
  requestPasswordReset,
  resetPassword,
};

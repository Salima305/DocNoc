const mongoose = require("mongoose");
const User = require("../models/User");
const DoctorProfile = require("../models/DoctorProfile");
const Specialty = require("../models/Specialty");

const crypto = require("crypto");
const RefreshToken = require("../models/RefreshToken");

const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const { OAuth2Client } = require("google-auth-library");

const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

const registerPatient = async ({ name, email, password }) => {
  const normalizedEmail = email.toLowerCase().trim();

  const existingUser = await User.findOne({
    email: normalizedEmail,
  });

  if (existingUser) {
    const error = new Error("Email already registered");
    error.statusCode = 409;
    throw error;
  }

  const passwordHash = await bcrypt.hash(password, 10);

  const user = await User.create({
    name,
    email: normalizedEmail,
    passwordHash,
    role: "Patient",
  });

  return {
    id: user._id,
    name: user.name,
    email: user.email,
    role: user.role,
  };
};

const registerDoctor = async ({
  name,
  email,
  password,
  phoneNumber,
  specialtyId,
  qualification,
  medicalLicenseNumber,
  experienceYears,
  consultationFee,
  clinicName,
  clinicAddress,
  bio,
}) => {
  const normalizedEmail = email.toLowerCase().trim();

  const existingUser = await User.findOne({
    email: normalizedEmail,
  });

  if (existingUser) {
    const error = new Error("Email already registered");
    error.statusCode = 409;
    throw error;
  }

  const specialty = await Specialty.findOne({
    _id: specialtyId,
    isActive: true,
  });

  if (!specialty) {
    const error = new Error("Selected specialty does not exist or is inactive");
    error.statusCode = 400;
    throw error;
  }

  const session = await mongoose.startSession();

  try {
    let doctor;

    await session.withTransaction(async () => {
      const passwordHash = await bcrypt.hash(password, 10);

      const [user] = await User.create(
        [
          {
            name,
            email: normalizedEmail,
            phoneNumber,
            passwordHash,
            role: "Doctor",
          },
        ],
        { session },
      );

      const [profile] = await DoctorProfile.create(
        [
          {
            userId: user._id,
            specialtyId: specialty._id,
            specialty: specialty.name,
            qualification,
            medicalLicenseNumber,
            experienceYears: experienceYears ?? 0,
            consultationFee,
            clinicName: clinicName ?? "",
            clinicAddress: clinicAddress ?? "",
            bio: bio ?? "",
          },
        ],
        { session },
      );

      doctor = {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        verificationStatus: profile.verificationStatus,
      };
    });

    return doctor;
  } finally {
    await session.endSession();
  }
};

const generateRefreshToken = async (userId) => {
  // Generate a cryptographically secure random token.
  const refreshToken = crypto.randomBytes(64).toString("hex");

  // Store only its SHA-256 hash in MongoDB.
  const tokenHash = crypto
    .createHash("sha256")
    .update(refreshToken)
    .digest("hex");

  const expiresAt = new Date(Date.now() + 7 * 24 * 60 * 60 * 1000);

  await RefreshToken.create({
    userId,
    tokenHash,
    expiresAt,
  });

  // Return the original token to Flutter.
  return refreshToken;
};

const createAuthSession = async (user, doctorProfile = null) => {
  const accessToken = jwt.sign(
    {
      userId: user._id,
      role: user.role,
    },
    process.env.JWT_ACCESS_SECRET,
    { expiresIn: "15m" },
  );

  const refreshToken = await generateRefreshToken(user._id);

  return {
    accessToken,
    refreshToken,
    user: {
      id: user._id,
      name: user.name,
      email: user.email,
      role: user.role,

      ...(user.role === "Doctor" && {
        verificationStatus: doctorProfile?.verificationStatus ?? null,
        rejectionReason: doctorProfile?.rejectionReason ?? null,
      }),
    },
  };
};

const loginUser = async ({ email, password }) => {
  const normalizedEmail = email.toLowerCase().trim();

  const user = await User.findOne({
    email: normalizedEmail,
  }).select("+passwordHash");

  if (
    !user ||
    !user.passwordHash ||
    !(await bcrypt.compare(password, user.passwordHash))
  ) {
    const error = new Error("Invalid email or password");
    error.statusCode = 401;
    throw error;
  }

  if (user.accountStatus !== "Active") {
    const error = new Error("Account is blocked");
    error.statusCode = 403;
    throw error;
  }

  let doctorProfile = null;

  if (user.role === "Doctor") {
    doctorProfile = await DoctorProfile.findOne({
      userId: user._id,
    }).select("verificationStatus rejectionReason");
  }

  return createAuthSession(user, doctorProfile);
};

// Google login
const googleLogin = async ({ idToken }) => {
  if (!idToken) {
    const error = new Error("Google ID token is required");
    error.statusCode = 400;
    throw error;
  }

  if (!process.env.GOOGLE_CLIENT_ID) {
    const error = new Error("Google authentication is not configured");
    error.statusCode = 500;
    throw error;
  }

  let ticket;

  try {
    ticket = await googleClient.verifyIdToken({
      idToken,
      audience: process.env.GOOGLE_CLIENT_ID,
    });
  } catch (verificationError) {
    const error = new Error("Invalid Google ID token");
    error.statusCode = 401;
    throw error;
  }

  const payload = ticket.getPayload();

  if (
    !payload ||
    !payload.sub ||
    !payload.email ||
    payload.email_verified !== true
  ) {
    const error = new Error("Google account email is not verified");
    error.statusCode = 401;
    throw error;
  }

  const googleId = payload.sub;
  const normalizedEmail = payload.email.toLowerCase().trim();

  let user = await User.findOne({ googleId });

  // Existing Google account
  if (user && user.email.toLowerCase().trim() !== normalizedEmail) {
    const error = new Error(
      "Google account email does not match the linked DocNoc account",
    );
    error.statusCode = 403;
    throw error;
  }

  if (!user) {
    const existingEmailUser = await User.findOne({
      email: normalizedEmail,
    });

    if (existingEmailUser) {
      // Do not link Google to a blocked account.
      if (existingEmailUser.accountStatus !== "Active") {
        const error = new Error("Account is blocked");
        error.statusCode = 403;
        throw error;
      }

      // Do not replace a different Google account already linked.
      if (
        existingEmailUser.googleId &&
        existingEmailUser.googleId !== googleId
      ) {
        const error = new Error(
          "A different Google account is already linked to this email",
        );
        error.statusCode = 409;
        throw error;
      }

      // Link Google to the existing DocNoc account.
      try {
        user = await User.findOneAndUpdate(
          {
            _id: existingEmailUser._id,
            $or: [
              { googleId: { $exists: false } },
              { googleId: null },
              { googleId },
            ],
          },
          {
            $set: { googleId },
          },
          {
            new: true,
            runValidators: true,
          },
        );

        if (!user) {
          const error = new Error(
            "Unable to link Google account. Please try again",
          );
          error.statusCode = 409;
          throw error;
        }
      } catch (updateError) {
        if (updateError.code === 11000) {
          const error = new Error(
            "This Google account is already linked to another DocNoc account",
          );
          error.statusCode = 409;
          throw error;
        }

        throw updateError;
      }
    } else {
      // No existing account: create a new Patient account.
      user = await User.create({
        name: payload.name || normalizedEmail.split("@")[0],
        email: normalizedEmail,
        googleId,
        role: "Patient",
        emailVerified: true,
      });
    }
  }

  if (user.accountStatus !== "Active") {
    const error = new Error("Account is blocked");
    error.statusCode = 403;
    throw error;
  }

  let doctorProfile = null;

  if (user.role === "Doctor") {
    doctorProfile = await DoctorProfile.findOne({
      userId: user._id,
    }).select("verificationStatus rejectionReason");
  }

  return createAuthSession(user, doctorProfile);
};

// Link Google account to an existing authenticated DocNoc account
const linkGoogleAccount = async ({ idToken }, authenticatedUserId) => {
  if (!idToken) {
    const error = new Error("Google ID token is required");
    error.statusCode = 400;
    throw error;
  }

  if (!process.env.GOOGLE_CLIENT_ID) {
    const error = new Error("Google authentication is not configured");
    error.statusCode = 500;
    throw error;
  }

  // Verify the Google ID token.
  let ticket;

  try {
    ticket = await googleClient.verifyIdToken({
      idToken,
      audience: process.env.GOOGLE_CLIENT_ID,
    });
  } catch (verificationError) {
    const error = new Error("Invalid Google ID token");
    error.statusCode = 401;
    throw error;
  }

  const payload = ticket.getPayload();

  if (
    !payload ||
    !payload.sub ||
    !payload.email ||
    payload.email_verified !== true
  ) {
    const error = new Error("Google account email is not verified");
    error.statusCode = 401;
    throw error;
  }

  const googleId = payload.sub;
  const normalizedEmail = payload.email.toLowerCase().trim();

  // Find the currently authenticated DocNoc user.
  const user = await User.findById(authenticatedUserId);

  if (!user) {
    const error = new Error("User account not found");
    error.statusCode = 404;
    throw error;
  }

  if (user.accountStatus !== "Active") {
    const error = new Error("Account is blocked");
    error.statusCode = 403;
    throw error;
  }

  // Google email must match the authenticated DocNoc account.
  if (user.email.toLowerCase().trim() !== normalizedEmail) {
    const error = new Error(
      "Google email must match your DocNoc account email",
    );
    error.statusCode = 403;
    throw error;
  }

  // Do not replace a different Google account already linked.
  if (user.googleId && user.googleId !== googleId) {
    const error = new Error("A different Google account is already linked");
    error.statusCode = 409;
    throw error;
  }

  // Prevent linking a Google identity belonging to another user.
  const existingGoogleUser = await User.findOne({ googleId });

  if (
    existingGoogleUser &&
    existingGoogleUser._id.toString() !== user._id.toString()
  ) {
    const error = new Error(
      "This Google account is already linked to another DocNoc account",
    );
    error.statusCode = 409;
    throw error;
  }

  try {
    // Atomic update: also protects against concurrent linking attempts.
    const linkedUser = await User.findOneAndUpdate(
      {
        _id: user._id,
        $or: [
          { googleId: { $exists: false } },
          { googleId: null },
          { googleId },
        ],
      },
      {
        $set: { googleId },
      },
      {
        new: true,
        runValidators: true,
      },
    );

    if (!linkedUser) {
      const error = new Error(
        "Unable to link Google account. Please try again",
      );
      error.statusCode = 409;
      throw error;
    }

    return {
      message: "Google account linked successfully",
    };
  } catch (updateError) {
    // Handle MongoDB unique-index conflicts.
    if (updateError.code === 11000) {
      const error = new Error(
        "This Google account is already linked to another DocNoc account",
      );
      error.statusCode = 409;
      throw error;
    }

    throw updateError;
  }
};

const refreshAccessToken = async (rawRefreshToken) => {
  if (!rawRefreshToken) {
    const error = new Error("Refresh token is required");
    error.statusCode = 400;
    throw error;
  }

  // Hash the token received from Flutter.
  const tokenHash = crypto
    .createHash("sha256")
    .update(rawRefreshToken)
    .digest("hex");

  const now = new Date();

  // Find and atomically revoke the active token.
  // Only one simultaneous refresh request can succeed.
  const storedToken = await RefreshToken.findOneAndUpdate(
    {
      tokenHash,
      revokedAt: null,
      expiresAt: { $gt: now },
    },
    {
      $set: { revokedAt: now },
    },
    { new: false },
  );

  if (!storedToken) {
    const error = new Error("Invalid or expired refresh token");
    error.statusCode = 401;
    throw error;
  }

  const user = await User.findById(storedToken.userId);

  if (!user || user.accountStatus !== "Active") {
    const error = new Error("User account is unavailable");
    error.statusCode = 401;
    throw error;
  }

  // Generate a new 15-minute access token.
  const accessToken = jwt.sign(
    {
      userId: user._id,
      role: user.role,
    },
    process.env.JWT_ACCESS_SECRET,
    { expiresIn: "15m" },
  );

  // Rotate the refresh token.
  const refreshToken = await generateRefreshToken(user._id);

  return {
    accessToken,
    refreshToken,
  };
};

const logoutUser = async (rawRefreshToken) => {
  if (!rawRefreshToken) {
    const error = new Error("Refresh token is required");
    error.statusCode = 400;
    throw error;
  }

  const tokenHash = crypto
    .createHash("sha256")
    .update(rawRefreshToken)
    .digest("hex");

  await RefreshToken.findOneAndUpdate(
    {
      tokenHash,
      revokedAt: null,
    },
    {
      $set: { revokedAt: new Date() },
    },
  );

  return {
    message: "Logged out successfully",
  };
};

module.exports = {
  registerPatient,
  registerDoctor,
  loginUser,
  refreshAccessToken,
  logoutUser,
  googleLogin,
  linkGoogleAccount,
};

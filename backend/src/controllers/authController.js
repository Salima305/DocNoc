const authService = require("../services/authService");

const passwordResetService = require("../services/passwordResetService");

// Patient registration
const registerPatient = async (req, res, next) => {
  try {
    const result = await authService.registerPatient(req.body);

    return res.status(201).json({
      success: true,
      message: "Patient registered successfully",
      data: result,
    });
  } catch (error) {
    next(error);
  }
};

// Doctor registration
const registerDoctor = async (req, res, next) => {
  try {
    const result = await authService.registerDoctor(req.body);

    return res.status(201).json({
      success: true,
      message: "Doctor registered successfully. Awaiting verification.",
      data: result,
    });
  } catch (error) {
    next(error);
  }
};

// Login
const login = async (req, res, next) => {
  try {
    const result = await authService.loginUser(req.body);

    return res.status(200).json({
      success: true,
      message: "Login successful",
      data: result,
    });
  } catch (error) {
    next(error);
  }
};

// Google login
const googleLogin = async (req, res, next) => {
  try {
    const result = await authService.googleLogin(req.body);

    return res.status(200).json({
      success: true,
      message: "Google login successful",
      data: result,
    });
  } catch (error) {
    next(error);
  }
};

const linkGoogleAccount = async (req, res, next) => {
  try {
    const result = await authService.linkGoogleAccount(
      req.body,
      req.user.userId,
    );

    return res.status(200).json({
      success: true,
      message: "Google account linked successfully",
      data: result,
    });
  } catch (error) {
    next(error);
  }
};

// Refresh access token
const refresh = async (req, res, next) => {
  try {
    const { refreshToken } = req.body;

    const result = await authService.refreshAccessToken(refreshToken);

    return res.status(200).json({
      success: true,
      message: "Token refreshed successfully",
      data: result,
    });
  } catch (error) {
    next(error);
  }
};

// Logout
const logout = async (req, res, next) => {
  try {
    const { refreshToken } = req.body;

    const result = await authService.logoutUser(refreshToken);

    return res.status(200).json({
      success: true,
      message: result.message,
    });
  } catch (error) {
    next(error);
  }
};

// NEW: Request password reset OTP
const forgotPassword = async (req, res, next) => {
  try {
    const result = await passwordResetService.requestPasswordReset(
      req.body.email,
    );

    return res.status(200).json({
      success: true,
      message: result.message,
    });
  } catch (error) {
    next(error);
  }
};

// NEW: Verify OTP and reset password
const resetPassword = async (req, res, next) => {
  try {
    const result = await passwordResetService.resetPassword(req.body);

    return res.status(200).json({
      success: true,
      message: result.message,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  registerPatient,
  registerDoctor,
  login,
  refresh,
  logout,
  forgotPassword,
  resetPassword,
  googleLogin,
  linkGoogleAccount,
};

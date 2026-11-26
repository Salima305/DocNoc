const express = require("express");

const authController = require("../controllers/authController");
const validate = require("../middleware/validateMiddleware");
const { authenticate } = require("../middleware/authMiddleware");

const {
  patientRegistrationSchema,
  doctorRegistrationSchema,
  loginSchema,
  forgotPasswordSchema,
  resetPasswordSchema,
  googleLoginSchema,
} = require("../validators/authValidator");

const router = express.Router();

// Patient registration
router.post(
  "/register/patient",
  validate(patientRegistrationSchema),
  authController.registerPatient,
);

// Doctor registration
router.post(
  "/register/doctor",
  validate(doctorRegistrationSchema),
  authController.registerDoctor,
);

router.post("/google", validate(googleLoginSchema), authController.googleLogin);

router.post(
  "/google/link",
  authenticate,
  validate(googleLoginSchema),
  authController.linkGoogleAccount,
);

// Login
router.post("/login", validate(loginSchema), authController.login);

// Refresh token
router.post("/refresh", authController.refresh);

// Logout
router.post("/logout", authController.logout);

// Forgot password - request OTP
router.post(
  "/forgot-password",
  validate(forgotPasswordSchema),
  authController.forgotPassword,
);

// Reset password - verify OTP and update password
router.post(
  "/reset-password",
  validate(resetPasswordSchema),
  authController.resetPassword,
);

module.exports = router;

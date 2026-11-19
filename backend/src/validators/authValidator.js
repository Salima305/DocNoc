const { z } = require("zod");

const nameSchema = z
  .string()
  .trim()
  .min(2, "Name must contain at least 2 characters")
  .regex(/^[\p{L}\p{M}]+(?:[ '\u2019-][\p{L}\p{M}]+)*$/u, "Invalid name");

const passwordSchema = z
  .string()
  .min(8, "Password must be at least 8 characters")
  .regex(/[A-Z]/, "Password must contain an uppercase letter")
  .regex(/[a-z]/, "Password must contain a lowercase letter")
  .regex(/[0-9]/, "Password must contain a number")
  .regex(/[^A-Za-z0-9]/, "Password must contain a special character");

const emailSchema = z.string().trim().email();

const patientRegistrationSchema = z.object({
  name: nameSchema,
  email: emailSchema,
  password: passwordSchema,
});

const doctorRegistrationSchema = patientRegistrationSchema.extend({
  phoneNumber: z
    .string()
    .trim()
    .regex(/^[6-9]\d{9}$/, "Enter a valid 10-digit phone number"),

  specialtyId: z
    .string()
    .regex(/^[0-9a-fA-F]{24}$/, "Valid specialty ID is required"),

  qualification: z.string().trim().min(2),

  medicalLicenseNumber: z
    .string()
    .trim()
    .min(2, "Valid medical license number is required"),

  experienceYears: z.coerce.number().min(0).optional(),

  consultationFee: z.coerce.number().positive(),

  clinicName: z.string().trim().optional(),

  clinicAddress: z.string().trim().optional(),

  bio: z.string().optional(),
});

const loginSchema = z.object({
  email: emailSchema,
  password: z.string().min(1),
});

// NEW: Request password reset OTP
const forgotPasswordSchema = z.object({
  email: emailSchema,
});

// NEW: Verify OTP and submit new password
const resetPasswordSchema = z.object({
  email: emailSchema,

  otp: z.string().regex(/^\d{6}$/, "OTP must contain exactly 6 digits"),

  newPassword: passwordSchema,
});

// Google login
const googleLoginSchema = z.object({
  idToken: z.string().min(1, "Google ID token is required"),
});

module.exports = {
  patientRegistrationSchema,
  doctorRegistrationSchema,
  loginSchema,
  forgotPasswordSchema,
  resetPasswordSchema,
  googleLoginSchema,
};

require("dotenv").config();

const mongoose = require("mongoose");
const bcrypt = require("bcryptjs");

const connectDB = require("../config/db");
const User = require("../src/models/User");

const seedAdmin = async () => {
  try {
    if (
      !process.env.ADMIN_NAME ||
      !process.env.ADMIN_EMAIL ||
      !process.env.ADMIN_PASSWORD
    ) {
      throw new Error("Admin environment variables are missing");
    }

    await connectDB();

    const email = process.env.ADMIN_EMAIL.toLowerCase().trim();

    const existingAdmin = await User.findOne({
      email,
      role: "Admin",
    });

    if (existingAdmin) {
      console.log("Admin account already exists.");
      return;
    }

    const existingUser = await User.findOne({ email });

    if (existingUser) {
      throw new Error("Email already belongs to a different user role");
    }

    const passwordHash = await bcrypt.hash(process.env.ADMIN_PASSWORD, 12);

    await User.create({
      name: process.env.ADMIN_NAME,
      email,
      passwordHash,
      role: "Admin",
      accountStatus: "Active",
    });

    console.log("Admin account created successfully.");
  } catch (error) {
    console.error("Admin seeding failed:", error.message);
    process.exitCode = 1;
  } finally {
    await mongoose.disconnect();
  }
};

seedAdmin();

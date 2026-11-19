const User = require("../models/User");

// Retrieve the logged-in patient's profile.
const getMyProfile = async (userId) => {
  const user = await User.findOne({
    _id: userId,
    role: "Patient",
  }).select("name email phoneNumber role");

  if (!user) {
    const error = new Error("Patient profile not found");
    error.statusCode = 404;
    throw error;
  }

  return user;
};

// Update the logged-in patient's profile.
const updateMyProfile = async (userId, updates) => {
  const user = await User.findOne({
    _id: userId,
    role: "Patient",
  });

  if (!user) {
    const error = new Error("Patient profile not found");
    error.statusCode = 404;
    throw error;
  }

  if (updates.name !== undefined) {
    const name = updates.name.trim();

    if (!name) {
      const error = new Error("Name cannot be empty");
      error.statusCode = 400;
      throw error;
    }

    user.name = name;
  }

  if (updates.phoneNumber !== undefined) {
    const phoneNumber = updates.phoneNumber.trim();

    user.phoneNumber = phoneNumber || null;
  }

  await user.save();

  return {
    id: user._id,
    name: user.name,
    email: user.email,
    phoneNumber: user.phoneNumber,
    role: user.role,
  };
};

module.exports = {
  getMyProfile,
  updateMyProfile,
};

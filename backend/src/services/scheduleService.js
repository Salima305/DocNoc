const DoctorSchedule = require("../models/DoctorSchedule");
const DoctorProfile = require("../models/DoctorProfile");

const saveDoctorSchedule = async (doctorId, weeklySchedule) => {
  const profile = await DoctorProfile.findOne({
    userId: doctorId,
    verificationStatus: "Approved",
  });

  if (!profile) {
    const error = new Error("Doctor profile must be approved first");
    error.statusCode = 403;
    throw error;
  }

  // Validate that each working period has a valid duration
  for (const period of weeklySchedule) {
    if (period.startTime >= period.endTime) {
      const error = new Error("End time must be after start time");
      error.statusCode = 400;
      throw error;
    }
  }

  // Check overlapping periods on the same weekday
  for (let i = 0; i < weeklySchedule.length; i++) {
    for (let j = i + 1; j < weeklySchedule.length; j++) {
      const first = weeklySchedule[i];
      const second = weeklySchedule[j];

      if (first.dayOfWeek !== second.dayOfWeek) {
        continue;
      }

      const overlaps =
        first.startTime < second.endTime && second.startTime < first.endTime;

      if (overlaps) {
        const error = new Error(
          `Overlapping working periods on weekday ${first.dayOfWeek}`,
        );
        error.statusCode = 400;
        throw error;
      }
    }
  }

  const schedule = await DoctorSchedule.findOneAndUpdate(
    { doctorId },
    { weeklySchedule, isActive: true },
    { new: true, upsert: true, runValidators: true },
  );

  return schedule;
};

const getDoctorSchedule = async (doctorId) => {
  return DoctorSchedule.findOne({ doctorId });
};

module.exports = { saveDoctorSchedule, getDoctorSchedule };

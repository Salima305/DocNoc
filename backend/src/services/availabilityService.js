const { DateTime } = require("luxon");
const DoctorSchedule = require("../models/DoctorSchedule");
const DoctorProfile = require("../models/DoctorProfile");
const Availability = require("../models/Availability");

const generateAvailability = async (doctorId) => {
  const profile = await DoctorProfile.findOne({
    userId: doctorId,
    verificationStatus: "Approved",
  });

  if (!profile) {
    const error = new Error("Approved doctor profile not found");
    error.statusCode = 403;
    throw error;
  }

  const schedule = await DoctorSchedule.findOne({
    doctorId,
    isActive: true,
  });

  if (!schedule) {
    const error = new Error("Doctor schedule not found");
    error.statusCode = 404;
    throw error;
  }

  const timezone = schedule.timezone || "Asia/Kolkata";
  const duration = profile.appointmentDurationMinutes;

  const now = DateTime.now().setZone(timezone);
  const generatedSlots = [];

  // Generate slots for the next 14 days
  for (let dayOffset = 0; dayOffset < 14; dayOffset++) {
    const date = now.plus({ days: dayOffset });
    const weekday = date.weekday; // Luxon: Mon=1 ... Sun=7; JS: Sun=0

    const periods = schedule.weeklySchedule.filter(
      (period) => period.dayOfWeek === weekday,
    );

    for (const period of periods) {
      const [startHour, startMinute] = period.startTime.split(":").map(Number);
      const [endHour, endMinute] = period.endTime.split(":").map(Number);

      let slotStart = date.set({
        hour: startHour,
        minute: startMinute,
        second: 0,
        millisecond: 0,
      });

      const periodEnd = date.set({
        hour: endHour,
        minute: endMinute,
        second: 0,
        millisecond: 0,
      });

      while (slotStart.plus({ minutes: duration }) <= periodEnd) {
        const slotEnd = slotStart.plus({ minutes: duration });

        if (slotStart > now) {
          generatedSlots.push({
            doctorId,
            startTime: slotStart.toUTC().toJSDate(),
            endTime: slotEnd.toUTC().toJSDate(),
          });
        }

        slotStart = slotEnd;
      }
    }
  }

  // Insert only new slots; never overwrite Reserved or Booked slots
  const operations = generatedSlots.map((slot) => ({
    updateOne: {
      filter: {
        doctorId: slot.doctorId,
        startTime: slot.startTime,
      },
      update: {
        $setOnInsert: {
          ...slot,
          status: "Available",
          reservationExpiresAt: null,
        },
      },
      upsert: true,
    },
  }));

  if (operations.length > 0) {
    await Availability.bulkWrite(operations, { ordered: false });
  }

  return { generatedCount: generatedSlots.length };
};

const getAvailableSlots = async (doctorId) => {
  const profile = await DoctorProfile.findOne({
    userId: doctorId,
    verificationStatus: "Approved",
  });

  if (!profile) {
    const error = new Error("Approved doctor profile not found");
    error.statusCode = 404;
    throw error;
  }

  const slots = await Availability.find({
    doctorId,
    status: "Available",
    startTime: { $gt: new Date() },
  }).sort({ startTime: 1 });

  return slots;
};

module.exports = { generateAvailability, getAvailableSlots };

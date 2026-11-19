require("dotenv").config();

const mongoose = require("mongoose");
const connectDB = require("../config/db");
const DoctorSchedule = require("../src/models/DoctorSchedule");

const migrate = async () => {
  try {
    await connectDB();

    const schedules = await DoctorSchedule.find({});

    let migrated = 0;

    for (const schedule of schedules) {
      let changed = false;

      for (const period of schedule.weeklySchedule) {
        if (period.dayOfWeek === 0) {
          period.dayOfWeek = 7;
          changed = true;
        }
      }

      if (changed) {
        await schedule.save();
        migrated++;
      }
    }

    console.log(`Migrated ${migrated} doctor schedules.`);
  } catch (error) {
    console.error("Schedule migration failed:", error);
    process.exitCode = 1;
  } finally {
    await mongoose.disconnect();
  }
};

migrate();

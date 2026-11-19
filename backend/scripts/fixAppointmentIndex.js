require("dotenv").config();

const mongoose = require("mongoose");
const connectDB = require("../config/db");
const Appointment = require("../src/models/Appointment");

const fixAppointmentIndex = async () => {
  try {
    await connectDB();

    const indexes = await Appointment.collection.indexes();

    for (const index of indexes) {
      const isOldIndex =
        index.unique === true &&
        index.key.availabilityId === 1 &&
        Object.keys(index.key).length === 1 &&
        index.name !== "unique_confirmed_appointment_per_slot";

      if (isOldIndex) {
        console.log("Removing old index:", index.name);
        await Appointment.collection.dropIndex(index.name);
      }
    }

    await Appointment.collection.createIndex(
      { availabilityId: 1 },
      {
        unique: true,
        partialFilterExpression: { status: "Confirmed" },
        name: "unique_confirmed_appointment_per_slot",
      },
    );

    console.log("Appointment index updated successfully.");
  } catch (error) {
    console.error("Index migration failed:", error);
    process.exitCode = 1;
  } finally {
    await mongoose.disconnect();
  }
};

fixAppointmentIndex();

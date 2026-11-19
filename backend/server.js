require("dotenv").config();

const express = require("express");
const cors = require("cors");

const connectDB = require("./config/db");

const healthRoutes = require("./src/routes/healthRoutes");
const authRoutes = require("./src/routes/authRoutes");
const doctorRoutes = require("./src/routes/doctorRoutes");
const adminRoutes = require("./src/routes/adminRoutes");
const scheduleRoutes = require("./src/routes/scheduleRoutes");
const appointmentRoutes = require("./src/routes/appointmentRoutes");
const paymentRoutes = require("./src/routes/paymentRoutes");
const specialtyRoutes = require("./src/routes/specialtyRoutes");
const errorHandler = require("./src/middleware/errorMiddleware");
const appointmentService = require("./src/services/appointmentService");
const prescriptionRoutes = require("./src/routes/prescriptionRoutes");
const reviewRoutes = require("./src/routes/reviewRoutes");
const patientRoutes = require("./src/routes/patientRoutes");

const app = express();

app.use(cors());
app.use(express.json());

app.use("/api/auth", authRoutes);
app.use("/api/doctors", doctorRoutes);
app.use("/api/admin", adminRoutes);
app.use("/api/doctor/schedule", scheduleRoutes);
app.use("/api/appointments", appointmentRoutes);
app.use("/api/payments", paymentRoutes);
app.use("/api/health", healthRoutes);
app.use("/api/specialties", specialtyRoutes);
app.use("/api/prescriptions", prescriptionRoutes);
app.use("/api/reviews", reviewRoutes);
app.use("/api/patients", patientRoutes);
app.use(errorHandler);

const PORT = process.env.PORT || 5000;

const startServer = async () => {
  await connectDB();

  // Check for expired reservations every 30 seconds.
  const expiryInterval = setInterval(async () => {
    try {
      await appointmentService.releaseExpiredReservations();
    } catch (error) {
      console.error("Reservation expiry processing failed:", error.message);
    }
  }, 30 * 1000);

  expiryInterval.unref();

  app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
  });
};

startServer().catch((error) => {
  console.error("Server startup failed:", error);
  process.exit(1);
});

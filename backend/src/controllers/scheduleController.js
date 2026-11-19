const scheduleService = require("../services/scheduleService");

const saveSchedule = async (req, res, next) => {
  try {
    const schedule = await scheduleService.saveDoctorSchedule(
      req.user.userId,
      req.body.weeklySchedule,
    );

    res.status(200).json({
      success: true,
      message: "Doctor schedule saved",
      data: schedule,
    });
  } catch (error) {
    next(error);
  }
};

const getSchedule = async (req, res, next) => {
  try {
    const schedule = await scheduleService.getDoctorSchedule(req.user.userId);

    res.status(200).json({
      success: true,
      data: schedule,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = { saveSchedule, getSchedule };

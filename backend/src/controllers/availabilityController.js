const availabilityService = require("../services/availabilityService");

const generateAvailability = async (req, res, next) => {
  try {
    const result = await availabilityService.generateAvailability(
      req.user.userId,
    );

    return res.status(201).json({
      success: true,
      message: "Availability generated successfully",
      data: result,
    });
  } catch (error) {
    next(error);
  }
};

const getAvailableSlots = async (req, res, next) => {
  try {
    const slots = await availabilityService.getAvailableSlots(
      req.params.doctorId,
    );

    return res.status(200).json({
      success: true,
      message: "Available slots retrieved successfully",
      data: slots,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = { generateAvailability, getAvailableSlots };

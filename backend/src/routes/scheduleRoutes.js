const express = require("express");
const { authenticate, authorize } = require("../middleware/authMiddleware");
const validate = require("../middleware/validateMiddleware");
const { scheduleSchema } = require("../validators/scheduleValidator");
const scheduleController = require("../controllers/scheduleController");

const router = express.Router();

router.use(authenticate, authorize("Doctor"));

router.get("/", scheduleController.getSchedule);
router.put("/", validate(scheduleSchema), scheduleController.saveSchedule);

module.exports = router;

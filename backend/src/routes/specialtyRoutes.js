const express = require("express");
const specialtyController = require("../controllers/specialtyController");

const router = express.Router();

router.get("/", specialtyController.getActiveSpecialties);

module.exports = router;

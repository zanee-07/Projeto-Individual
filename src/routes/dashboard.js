var express = require("express");
var router = express.Router();

var dashboardController = require("../controllers/dashboardController");

// GET /dashboard-dados?dias=30&modo=0 (sempre os dados da dona)
router.get("/", function (req, res) {
    dashboardController.buscar(req, res);
});

module.exports = router;

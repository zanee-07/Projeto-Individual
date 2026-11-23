var express = require("express");
var router = express.Router();

var dashboardController = require("../controllers/dashboardController");

// GET /dashboard-dados/:idUsuario?dias=30&modo=0
router.get("/:idUsuario", function (req, res) {
    dashboardController.buscar(req, res);
});

module.exports = router;

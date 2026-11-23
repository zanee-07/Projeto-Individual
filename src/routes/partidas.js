var express = require("express");
var router = express.Router();

var partidaController = require("../controllers/partidaController");

// Recebe a partida do dashboard e encaminha para o controller
router.post("/", function (req, res) {
    partidaController.registrarPartida(req, res);
});

module.exports = router;

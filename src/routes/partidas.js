var express = require("express");
var router = express.Router();

var partidaController = require("../controllers/partidaController");

router.post("/", function (req, res) {
    partidaController.registrarPartida(req, res);
});

module.exports = router;

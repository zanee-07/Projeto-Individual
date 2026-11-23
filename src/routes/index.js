var express = require("express");
var router = express.Router();

// Rota raiz (/) da API: responde para confirmar que o servidor está no ar.
router.get("/", function (req, res) {
    res.render("index");
});

module.exports = router;
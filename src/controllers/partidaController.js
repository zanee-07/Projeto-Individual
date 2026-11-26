var partidaModel = require("../models/partidaModel");

// Confere se o texto é um número inteiro não negativo (só dígitos, sem sinal nem vírgula).
function ehInteiroPositivo(valor) {
    let texto = String(valor);
    if (texto.length == 0) {
        return false;
    }
    let digitos = "0123456789";
    for (let i = 0; i < texto.length; i++) {
        if (!digitos.includes(texto[i])) {
            return false;
        }
    }
    return true;
}

// Recebe os dados da partida, valida e manda para o model (mesmo caminho do cadastro).
function registrarPartida(req, res) {
    // Só a dona registra partidas: qualquer outro usuário recebe 403
    if (Number(req.body.idUsuarioServer) != Number(process.env.DONA_ID || 1)) {
        res.status(403).send("Apenas a dona pode registrar partidas.");
        return;
    }

    var idUsuario = req.body.idUsuarioServer;
    var idModo = req.body.modoServer;
    var resultado = req.body.resultadoServer;
    var abates = req.body.abatesServer;
    var mortes = req.body.mortesServer;

    if (idUsuario == undefined) {
        res.status(400).send("Usuário não identificado. Entre novamente.");
    } else if (idModo == undefined || idModo < 1 || idModo > 4) {
        // Os modos são Swords (1), Axe (2), UHC (3) e SMP (4), na ordem do script-tabelas.sql
        res.status(400).send("Modalidade inválida.");
    } else if (resultado != "vitoria" && resultado != "derrota") {
        res.status(400).send("O resultado precisa ser vitória ou derrota.");
    } else if (!ehInteiroPositivo(abates)) {
        res.status(400).send("Abates precisa ser um número inteiro, igual ou maior que zero.");
    } else if (!ehInteiroPositivo(mortes)) {
        res.status(400).send("Mortes precisa ser um número inteiro, igual ou maior que zero.");
    } else {
        partidaModel.registrarPartida(idUsuario, idModo, resultado, Number(abates), Number(mortes))
            .then(function (resultadoBanco) {
                res.json({ id: resultadoBanco.insertId });
            })
            .catch(function (erro) {
                console.log(erro);
                console.log("\nHouve um erro ao registrar a partida! Erro: ", erro.sqlMessage);
                res.status(500).send("Não foi possível registrar a partida.");
            });
    }
}

module.exports = {
    registrarPartida
};

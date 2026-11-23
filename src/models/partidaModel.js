var database = require("../database/config");

// Registra uma partida da dona (partida) e a participação dela como aliado (participacao).
// As duas inserções usam ?, para evitar SQL injection.
// Se a participação falhar, a partida é apagada para não ficar sem participante.
// Retorna o resultado do INSERT em partida (insertId).
function registrarPartida(idUsuario, idModo, resultado, abates, mortes) {
    console.log("ACESSEI O PARTIDA MODEL \n \n\t\t >> function registrarPartida():", idUsuario, idModo, resultado, abates, mortes);

    var sqlPartida = `
        INSERT INTO partida (fk_dona, fk_modo, data_hora, resultado, atualizado_em)
        VALUES (?, ?, NOW(), ?, NOW());
    `;
    console.log("Executando a instrução SQL: \n" + sqlPartida);

    return database.executar(sqlPartida, [idUsuario, idModo, resultado]).then(function (resultadoPartida) {
        var idPartida = resultadoPartida.insertId;

        var sqlParticipacao = `
            INSERT INTO participacao (fk_usuario, fk_partida, lado, abates, mortes)
            VALUES (?, ?, 'aliado', ?, ?);
        `;
        console.log("Executando a instrução SQL: \n" + sqlParticipacao);

        return database.executar(sqlParticipacao, [idUsuario, idPartida, abates, mortes])
            .then(function () {
                return resultadoPartida;
            })
            .catch(function (erro) {
                return database.executar("DELETE FROM partida WHERE id = ?;", [idPartida])
                    .then(function () {
                        throw erro;
                    });
            });
    });
}

module.exports = {
    registrarPartida
};

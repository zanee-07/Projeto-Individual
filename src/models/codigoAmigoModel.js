var database = require("../database/config");

function buscarDisponivel(codigo) {
    var instrucaoSql = `
        SELECT id FROM codigo_amigo WHERE codigo = ? AND fk_usuario_convidado IS NULL;
    `;
    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql, [codigo]);
}

function marcarUsado(codigoId, usuarioId) {
    var instrucaoSql = `
        UPDATE codigo_amigo SET fk_usuario_convidado = ?, usado_em = NOW() WHERE id = ? AND fk_usuario_convidado IS NULL;
    `;
    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql, [usuarioId, codigoId]);
}

module.exports = {
    buscarDisponivel,
    marcarUsado
};

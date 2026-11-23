var database = require("../database/config");

// Login: o e-mail e a senha ficam na tabela login (fraca, 1:1 com usuario).
function autenticar(email, senha) {
    console.log("ACESSEI O USUARIO MODEL \n \n\t\t >> Se aqui der erro de 'Error: connect ECONNREFUSED',\n \t\t >> verifique suas credenciais de acesso ao banco\n \t\t >> e se o servidor de seu BD está rodando corretamente. \n\n function autenticar(): ", email);

    var instrucaoSql = `
        SELECT u.id, u.nome, l.email, u.cpf
        FROM login l
        JOIN usuario u ON u.id = l.fk_usuario
        WHERE l.email = ? AND l.senha = ?;
    `;
    console.log("Executando a instrução SQL: \n" + instrucaoSql);
    return database.executar(instrucaoSql, [email, senha]);
}

// Cadastro: grava o usuário e, em seguida, o login ligado a ele.
// Se o login falhar, o usuário é apagado para não ficar um cadastro pela metade (cpf é único).
// Retorna o resultado do INSERT em usuario (insertId), usado para marcar o código de amigo.
function cadastrar(nome, email, senha, cpf) {
    console.log("ACESSEI O USUARIO MODEL \n \n\t\t >> function cadastrar():", nome, email, cpf);

    var sqlUsuario = `
        INSERT INTO usuario (nome, cpf) VALUES (?, ?);
    `;
    console.log("Executando a instrução SQL: \n" + sqlUsuario);

    return database.executar(sqlUsuario, [nome, cpf]).then(function (resultadoUsuario) {
        var idUsuario = resultadoUsuario.insertId;

        var sqlLogin = `
            INSERT INTO login (fk_usuario, email, senha) VALUES (?, ?, ?);
        `;
        console.log("Executando a instrução SQL: \n" + sqlLogin);

        return database.executar(sqlLogin, [idUsuario, email, senha])
            .then(function () {
                return resultadoUsuario;
            })
            .catch(function (erro) {
                return database.executar("DELETE FROM usuario WHERE id = ?;", [idUsuario])
                    .then(function () {
                        throw erro;
                    });
            });
    });
}

module.exports = {
    autenticar,
    cadastrar
};

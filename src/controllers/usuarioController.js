var usuarioModel = require("../models/usuarioModel");
var codigoAmigoModel = require("../models/codigoAmigoModel");

// Recebe e-mail e senha do login, chama o model e responde com os dados do usuário ou com o erro.
function autenticar(req, res) {
    var email = req.body.emailServer;
    var senha = req.body.senhaServer;

    if (email == undefined) {
        res.status(400).send("Seu email está undefined!");
    } else if (senha == undefined) {
        res.status(400).send("Sua senha está indefinida!");
    } else {

        usuarioModel.autenticar(email, senha)
            .then(
                function (resultadoAutenticar) {
                    console.log(`\nResultados encontrados: ${resultadoAutenticar.length}`);
                    console.log(`Resultados: ${JSON.stringify(resultadoAutenticar)}`); // transforma JSON em String

                    if (resultadoAutenticar.length == 1) {
                        console.log(resultadoAutenticar);

                        res.json({
                            id: resultadoAutenticar[0].id,
                            email: resultadoAutenticar[0].email,
                            nome: resultadoAutenticar[0].nome,
                            cpf: resultadoAutenticar[0].cpf,
                            ehDona: resultadoAutenticar[0].id == (process.env.DONA_ID || 1)
                        });
                    } else if (resultadoAutenticar.length == 0) {
                        res.status(403).send("Email e/ou senha inválido(s)");
                    } else {
                        res.status(403).send("Mais de um usuário com o mesmo login e senha!");
                    }
                }
            ).catch(
                function (erro) {
                    console.log(erro);
                    console.log("\nHouve um erro ao realizar o login! Erro: ", erro.sqlMessage);
                    res.status(500).send("Não foi possível entrar agora. Tente novamente.");
                }
            );
    }

}

// Validações do servidor (mesma regra do cadastro.html).
// Usam só: length, includes, indexOf, endsWith, toLowerCase/toUpperCase, comparações e for com índice.
// Retornam a mensagem de erro, ou "" quando os valores estão corretos.
function validarCadastro(nome, email, senha, cpf) {
    if (nome.replaceAll(" ", "").length < 2) {
        return "O nome precisa ter pelo menos 2 letras.";
    }

    if (email.includes(" ")) {
        return "O e-mail não pode ter espaços.";
    }
    if (!email.includes("@")) {
        return "O e-mail precisa ter o caractere @.";
    }
    if (!(email.endsWith(".com") || email.endsWith(".br"))) {
        return "O e-mail precisa terminar com .com ou .br.";
    }
    let indiceArroba = email.indexOf("@");
    // Acha onde começa o ".com" ou o ".br" no e-mail
    let indicePonto;
    if (email.endsWith(".com")) {
      indicePonto = email.indexOf(".com");
    } else {
      indicePonto = email.indexOf(".br");
    }
    if (indiceArroba == 0) {
        return "O e-mail precisa ter texto antes do @.";
    }
    if (indicePonto - indiceArroba < 2) {
        return "O e-mail precisa ter um domínio entre o @ e o .com/.br.";
    }

    if (senha.length < 8) {
        return "A senha precisa ter pelo menos 8 caracteres.";
    }
    if (senha.includes(" ")) {
        return "A senha não pode ter espaços.";
    }
    let numeros = "0123456789";
    let simbolos = "!@#$%&*?-_.";
    let temNumero = false;
    let temSimbolo = false;
    for (let i = 0; i < senha.length; i++) {
        if (numeros.includes(senha[i])) {
            temNumero = true;
        }
        if (simbolos.includes(senha[i])) {
            temSimbolo = true;
        }
    }
    if (senha == senha.toLowerCase()) {
        return "A senha precisa ter pelo menos uma letra maiúscula.";
    }
    if (senha == senha.toUpperCase()) {
        return "A senha precisa ter pelo menos uma letra minúscula.";
    }
    if (!temNumero) {
        return "A senha precisa ter pelo menos um número.";
    }
    if (!temSimbolo) {
        return "A senha precisa ter pelo menos um símbolo (ex.: ! @ # $ % & * ? - _ .).";
    }

    if (cpf.length != 11) {
        return "O CPF precisa ter 11 números.";
    }
    for (let i = 0; i < cpf.length; i++) {
        if (!numeros.includes(cpf[i])) {
            return "O CPF deve conter apenas números.";
        }
    }
    return "";
}

// Recebe os dados do cadastro: confere o código de amigo, cadastra o usuário e marca o código como usado.
function cadastrar(req, res) {
    // Crie uma variável que vá recuperar os valores do arquivo cadastro.html
    var nome = req.body.nomeServer;
    var email = req.body.emailServer;
    var senha = req.body.senhaServer;
    var cpf = req.body.cpfServer;
    var codigoAmigo = req.body.codigoAmigoServer;

    // Faça as validações dos valores
    if (nome == undefined) {
        res.status(400).send("Seu nome está undefined!");
    } else if (email == undefined) {
        res.status(400).send("Seu email está undefined!");
    } else if (senha == undefined) {
        res.status(400).send("Sua senha está undefined!");
    } else if (cpf == undefined) {
        res.status(400).send("Seu cpf  está undefined!");
    } else if (codigoAmigo == undefined) {
        res.status(400).send("Seu código de amigo está undefined!");
    } else if (validarCadastro(nome, email, senha, cpf) != "") {
        res.status(400).send(validarCadastro(nome, email, senha, cpf));
    } else {

        // 1) confere se o código de amigo existe e ainda não foi usado
        // 2) cadastra o usuário
        // 3) marca o código como usado por esse usuário
        codigoAmigoModel.buscarDisponivel(codigoAmigo)
            .then(function (codigos) {
                if (codigos.length == 0) {
                    res.status(400).send("Código de amigo inválido ou já utilizado.");
                    return;
                }

                return usuarioModel.cadastrar(nome, email, senha, cpf)
                    .then(function (resultado) {
                        return codigoAmigoModel.marcarUsado(codigos[0].id, resultado.insertId)
                            .then(function () {
                                res.json(resultado);
                            });
                    });
            }).catch(
                function (erro) {
                    console.log(erro);
                    console.log(
                        "\nHouve um erro ao realizar o cadastro! Erro: ",
                        erro.sqlMessage
                    );
                    // Erro de dado repetido (CPF ou e-mail já cadastrados): mensagem em português
                    if (erro.code == "ER_DUP_ENTRY") {
                        let mensagem = "Este dado já está cadastrado.";
                        if (erro.sqlMessage.includes("cpf")) {
                            mensagem = "Este CPF já está cadastrado.";
                        } else if (erro.sqlMessage.includes("email")) {
                            mensagem = "Este e-mail já está cadastrado.";
                        }
                        res.status(400).send(mensagem);
                    } else {
                        res.status(500).send("Não foi possível concluir o cadastro. Tente novamente.");
                    }
                }
            );
    }
}

module.exports = {
    autenticar,
    cadastrar
}
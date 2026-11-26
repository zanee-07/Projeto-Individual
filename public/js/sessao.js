// sessão
function validarSessao() {
    var email = sessionStorage.EMAIL_USUARIO;
    var nome = sessionStorage.NOME_USUARIO;

    var b_usuario = document.getElementById("b_usuario");

    if (email != null && nome != null) {
        // só mostra o nome se a página tiver o elemento (nem todas as telas têm)
        if (b_usuario) {
            b_usuario.innerHTML = nome;
        }
        // esconde os itens que só a dona usa (classe somente-dona), para quem não é a dona
        if (sessionStorage.EH_DONA != "1") {
            var itensDona = document.querySelectorAll(".somente-dona");
            for (var i = 0; i < itensDona.length; i++) {
                itensDona[i].style.display = "none";
            }
        }
    } else {
        window.location = "../login.html";
    }
}

// Apaga os dados do login do navegador e volta para a tela de login (botão Sair).
function limparSessao() {
    sessionStorage.clear();
    window.location = "../login.html";
}

// carregamento (loading)
function aguardar() {
    var divAguardar = document.getElementById("div_aguardar");
    divAguardar.style.display = "flex";
}

// Esconde o carregamento e, se houver texto, mostra a mensagem de erro.
function finalizarAguardar(texto) {
    var divAguardar = document.getElementById("div_aguardar");
    divAguardar.style.display = "none";

    var divErrosLogin = document.getElementById("div_erros_login");
    if (texto) {
        divErrosLogin.style.display = "flex";
        divErrosLogin.innerHTML = texto;
    }
}


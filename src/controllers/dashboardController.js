var dashboardModel = require("../models/dashboardModel");

function ehInteiroNaoNegativo(valor) {
    var texto = String(valor);
    if (texto.length == 0) {
        return false;
    }
    var digitos = "0123456789";
    for (var i = 0; i < texto.length; i++) {
        if (!digitos.includes(texto[i])) {
            return false;
        }
    }
    return true;
}

function porcentagem(parte, total) {
    if (total == 0) {
        return null;
    }
    return Number((parte * 100 / total).toFixed(0));
}

function calcularNivel(niveis, vitoriasTotais) {
    var atual = null;
    var proximo = null;

    for (var i = 0; i < niveis.length; i++) {
        if (vitoriasTotais >= niveis[i].vitorias_minimas) {
            atual = niveis[i];
        } else if (proximo == null) {
            proximo = niveis[i];
        }
    }

    return {
        atual: atual ? atual.nome : null,
        proximo: proximo ? proximo.nome : null,
        vitoriasTotais: vitoriasTotais,
        faltam: proximo ? proximo.vitorias_minimas - vitoriasTotais : null
    };
}

function buscar(req, res) {
    var idUsuario = process.env.DONA_ID || 1;
    var dias = req.query.dias == undefined ? 30 : req.query.dias;
    var modo = req.query.modo == undefined ? 0 : req.query.modo;

    if (!ehInteiroNaoNegativo(dias) || !ehInteiroNaoNegativo(modo)) {
        res.status(400).send("Período ou modo inválido.");
        return;
    }

    var porMes = Number(dias) == 0 || Number(dias) > 60;

    Promise.all([
        dashboardModel.resumo(idUsuario, dias, modo),
        dashboardModel.abatesMortes(idUsuario, dias, modo),
        dashboardModel.vitoriasTotais(idUsuario),
        dashboardModel.niveis(),
        dashboardModel.vitoriasPorModo(idUsuario, dias),
        dashboardModel.serie(idUsuario, dias, modo, porMes),
        dashboardModel.ultimas(idUsuario)
    ]).then(function (resultados) {
        var resumo = resultados[0][0];
        var placar = resultados[1][0];
        var total = resultados[2][0];
        var niveis = resultados[3];
        var modos = resultados[4];
        var pontos = resultados[5];
        var ultimas = resultados[6];

        var partidas = Number(resumo.partidas);
        var vitorias = Number(resumo.vitorias) || 0;
        var derrotas = Number(resumo.derrotas) || 0;
        var abates = Number(placar.abates) || 0;
        var mortes = Number(placar.mortes) || 0;

        res.json({
            periodo: { dias: Number(dias), modo: Number(modo) },
            kpis: {
                partidas: partidas,
                vitorias: vitorias,
                derrotas: derrotas,
                taxaVitoria: porcentagem(vitorias, partidas),
                abates: abates,
                mortes: mortes,
                kd: mortes == 0 ? abates : Number((abates / mortes).toFixed(2))
            },
            nivel: calcularNivel(niveis, Number(total.vitorias) || 0),
            modos: modos.map(function (m) {
                return { modo: m.modo, vitorias: Number(m.vitorias) };
            }),
            serie: pontos.map(function (p) {
                var abates = Number(p.abates) || 0;
                var mortes = Number(p.mortes) || 0;
                return {
                    rotulo: p.rotulo,
                    vitorias: Number(p.vitorias) || 0,
                    derrotas: Number(p.derrotas) || 0,
                    kd: mortes == 0 ? abates : Number((abates / mortes).toFixed(2))
                };
            }),
            ultimas: ultimas.reverse().map(function (u) {
                return {
                    modo: u.modo,
                    resultado: u.resultado,
                    abates: u.abates,
                    mortes: u.mortes,
                    data: u.data
                };
            })
        });
    }).catch(function (erro) {
        console.log(erro);
        res.status(500).send("Não foi possível carregar os dados da dashboard.");
    });
}

module.exports = {
    buscar
};

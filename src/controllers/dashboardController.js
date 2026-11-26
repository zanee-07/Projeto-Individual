var dashboardModel = require("../models/dashboardModel");

// Confere se o texto é um número inteiro não negativo (só dígitos).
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

// Porcentagem inteira com toFixed (sem Math)
function porcentagem(parte, total) {
    if (total == 0) {
        return null;
    }
    return Number((parte * 100 / total).toFixed(0));
}

// Descobre o nível atual e o próximo, a partir das vitórias totais e da tabela nivel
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

// GET /dashboard-dados?dias=30&modo=0
// Dashboard única: sempre mostra os dados da dona (DONA_ID do .env; padrão 1).
// dias: 0 = todo o histórico. modo: 0 = todos os modos (1 Swords, 2 Axe, 3 UHC, 4 SMP).
function buscar(req, res) {
    // A dashboard é única: o id vem do servidor (dona), nunca da URL
    var idUsuario = process.env.DONA_ID || 1;
    var dias = req.query.dias == undefined ? 30 : req.query.dias;
    var modo = req.query.modo == undefined ? 0 : req.query.modo;

    if (!ehInteiroNaoNegativo(dias) || !ehInteiroNaoNegativo(modo)) {
        res.status(400).send("Período ou modo inválido.");
        return;
    }

    // Período longo (mais de 60 dias ou todo o histórico) mostra um ponto por mês; senão, um ponto por dia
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
            // vitórias e derrotas em cada dia ou mês do período, do mais antigo para o mais novo
            // K/D de cada período: abates / mortes (se não houver morte, o K/D é o número de abates)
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

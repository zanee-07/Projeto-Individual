var database = require("../database/config");

// Todas as consultas usam ? para os valores (evita SQL injection).
// "dias = 0" significa "todo o histórico". "modo = 0" significa "todos os modos".

// Partidas, vitórias e derrotas do período (dona = usuário logado)
function resumo(idUsuario, dias, modo) {
    var instrucao = `
        SELECT COUNT(*) AS partidas,
               SUM(p.resultado = 'vitoria') AS vitorias,
               SUM(p.resultado = 'derrota') AS derrotas
        FROM partida p
        WHERE p.fk_dona = ?
          AND (? = 0 OR TIMESTAMPDIFF(DAY, p.data_hora, NOW()) <= ?)
          AND (? = 0 OR p.fk_modo = ?);
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao, [idUsuario, dias, dias, modo, modo]);
}

// Abates e mortes do período: ficam na própria partida (são só da dona)
function abatesMortes(idUsuario, dias, modo) {
    var instrucao = `
        SELECT SUM(p.abates) AS abates, SUM(p.mortes) AS mortes
        FROM partida p
        WHERE p.fk_dona = ?
          AND (? = 0 OR TIMESTAMPDIFF(DAY, p.data_hora, NOW()) <= ?)
          AND (? = 0 OR p.fk_modo = ?);
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao, [idUsuario, dias, dias, modo, modo]);
}

// Vitórias de todo o histórico, para calcular o nível atual
function vitoriasTotais(idUsuario) {
    var instrucao = `
        SELECT COUNT(*) AS vitorias FROM partida WHERE fk_dona = ? AND resultado = 'vitoria';
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao, [idUsuario]);
}

// Níveis, do menor para o maior
function niveis() {
    var instrucao = `
        SELECT nome, ordem, vitorias_minimas FROM nivel ORDER BY ordem;
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao);
}

// Vitórias por modo, no período (sempre mostra todos os modos)
function vitoriasPorModo(idUsuario, dias) {
    var instrucao = `
        SELECT m.nome AS modo, COUNT(*) AS vitorias
        FROM partida p
        JOIN modo m ON m.id = p.fk_modo
        WHERE p.fk_dona = ?
          AND p.resultado = 'vitoria'
          AND (? = 0 OR TIMESTAMPDIFF(DAY, p.data_hora, NOW()) <= ?)
        GROUP BY m.id, m.nome
        ORDER BY vitorias DESC;
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao, [idUsuario, dias, dias]);
}

// Vitórias e derrotas ao longo do período: por dia (períodos curtos) ou por mês (períodos longos).
// porMes = true agrupa pelo primeiro dia do mês; o rótulo é formatado por fora do GROUP BY (ONLY_FULL_GROUP_BY).
function serie(idUsuario, dias, modo, porMes) {
    var agrupamento = porMes ? "DATE(DATE_FORMAT(p.data_hora, '%Y-%m-01'))" : "DATE(p.data_hora)";
    var rotulo = porMes ? "DATE_FORMAT(d.periodo, '%m/%Y')" : "DATE_FORMAT(d.periodo, '%d/%m')";
    var instrucao = `
        SELECT ${rotulo} AS rotulo, d.vitorias, d.derrotas, d.abates, d.mortes
        FROM (
            SELECT ${agrupamento} AS periodo,
                   SUM(p.resultado = 'vitoria') AS vitorias,
                   SUM(p.resultado = 'derrota') AS derrotas,
                   SUM(p.abates) AS abates,
                   SUM(p.mortes) AS mortes
            FROM partida p
            WHERE p.fk_dona = ?
              AND (? = 0 OR TIMESTAMPDIFF(DAY, p.data_hora, NOW()) <= ?)
              AND (? = 0 OR p.fk_modo = ?)
            GROUP BY ${agrupamento}
        ) d
        ORDER BY d.periodo;
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao, [idUsuario, dias, dias, modo, modo]);
}

// Últimas 10 partidas do usuário, da mais recente para a mais antiga
function ultimas(idUsuario) {
    var instrucao = `
        SELECT m.nome AS modo, p.resultado, p.abates, p.mortes,
               DATE_FORMAT(p.data_hora, '%d/%m %H:%i') AS data
        FROM partida p
        JOIN modo m ON m.id = p.fk_modo
        WHERE p.fk_dona = ?
        ORDER BY p.data_hora DESC
        LIMIT 10;
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao, [idUsuario]);
}

module.exports = {
    resumo,
    abatesMortes,
    vitoriasTotais,
    niveis,
    vitoriasPorModo,
    serie,
    ultimas
};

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

// Abates e mortes do período: as linhas de participacao em que o usuário jogou
function abatesMortes(idUsuario, dias, modo) {
    var instrucao = `
        SELECT SUM(pa.abates) AS abates, SUM(pa.mortes) AS mortes
        FROM participacao pa
        JOIN partida p ON p.id = pa.fk_partida
        WHERE pa.fk_usuario = ?
          AND p.fk_dona = ?
          AND (? = 0 OR TIMESTAMPDIFF(DAY, p.data_hora, NOW()) <= ?)
          AND (? = 0 OR p.fk_modo = ?);
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao, [idUsuario, idUsuario, dias, dias, modo, modo]);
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

// Partidas e vitórias por dia (últimos 7 dias com partida)
function porDia(idUsuario, modo) {
    // Subconsulta: agrupa por dia (DATE) e formata o rótulo por fora, para o MySQL aceitar em ONLY_FULL_GROUP_BY
    var instrucao = `
        SELECT DATE_FORMAT(d.dia_data, '%d/%m') AS dia,
               d.partidas,
               d.vitorias
        FROM (
            SELECT DATE(p.data_hora) AS dia_data,
                   COUNT(*) AS partidas,
                   SUM(CASE WHEN p.resultado = 'vitoria' THEN 1 ELSE 0 END) AS vitorias
            FROM partida p
            WHERE p.fk_dona = ?
              AND (? = 0 OR p.fk_modo = ?)
            GROUP BY DATE(p.data_hora)
        ) d
        ORDER BY d.dia_data DESC
        LIMIT 7;
    `;
    console.log("Executando a instrução SQL: \n" + instrucao);
    return database.executar(instrucao, [idUsuario, modo, modo]);
}

// Últimas 10 partidas do usuário, da mais recente para a mais antiga
function ultimas(idUsuario) {
    var instrucao = `
        SELECT m.nome AS modo, p.resultado, pa.abates, pa.mortes,
               DATE_FORMAT(p.data_hora, '%d/%m %H:%i') AS data
        FROM partida p
        JOIN modo m ON m.id = p.fk_modo
        JOIN participacao pa ON pa.fk_partida = p.id AND pa.fk_usuario = p.fk_dona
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
    porDia,
    ultimas
};

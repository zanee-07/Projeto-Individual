-- =====================================================================
-- PvP Tracker: script completo (estrutura + modos/níveis + dados de teste + consultas)
--
-- COMO USAR:
--   Rode este arquivo inteiro num MySQL onde o banco pvptracker ainda NÃO existe.
--   Ele cria o banco, as tabelas, os modos e níveis, e depois insere os dados de teste.
--   Os dados são fictícios; as senhas não são reais.
--
-- Não rode em um banco de uso real: ele insere dados de teste.
-- =====================================================================

-- Modelo PvP Tracker (versão 2)
-- Relações:
--   usuario 1:1 login             (login é FRACO: depende de usuario; opcional, só é necessário para ver a dashboard)
--   usuario 1:1 codigo_amigo      (cada usuário entra com no máximo um código; código ainda não usado não tem usuário)
--   modo    1:n partida
--   usuario 1:n partida           (partida pertence à dona: fk_dona)
--   partida 1:n participacao
--   usuario n:n partida           (via participacao: aliados e inimigos cadastrados)

CREATE DATABASE pvptracker;
USE pvptracker;

-- Quem se cadastra no PvP Tracker (dados pessoais)
CREATE TABLE usuario (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE
);

-- FRACO: o login depende de usuario. A chave primária é composta: id (própria) + fk_usuario.
-- UNIQUE em fk_usuario mantém o 1:1: cada usuário tem no máximo um login.
-- O login é opcional para o usuário: quem não precisa ver a dashboard pode não ter login.
CREATE TABLE login (
    id INT AUTO_INCREMENT,
    fk_usuario INT NOT NULL UNIQUE,
    email VARCHAR(50) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    ultimo_acesso DATETIME,
    CONSTRAINT pfLogin PRIMARY KEY (id, fk_usuario),
    CONSTRAINT chkEmail CHECK (email LIKE '%@%'),
    CONSTRAINT fkLoginUsuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id)
);

-- Código de amigo: só a dona cria. Cada código é usado por no máximo um usuário (1:1).
-- fk_usuario_convidado NULL = código ainda disponível.
CREATE TABLE codigo_amigo (
    id INT PRIMARY KEY AUTO_INCREMENT,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    fk_usuario_convidado INT UNIQUE,
    usado_em DATETIME,
    CONSTRAINT fkCodigoUsuario FOREIGN KEY (fk_usuario_convidado) REFERENCES usuario(id)
);

-- Modos de jogo (Swords, Axe, UHC e SMP)
CREATE TABLE modo (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(20) NOT NULL UNIQUE
);

-- Níveis (Carvão até Netherite). "ordem" vai de 1 a 5.
-- Não tem relação: o nível atual é calculado pelas vitórias e vitorias_minimas.
CREATE TABLE nivel (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(20) NOT NULL,
    ordem TINYINT NOT NULL UNIQUE,
    vitorias_minimas INT NOT NULL,
    CONSTRAINT chkVitorias CHECK (vitorias_minimas >= 0)
);

-- Uma partida, sempre da dona (fk_dona). O resultado vale para aliados e inimigos.
-- A dona entra em participacao em toda partida, com lado = 'aliado' (regra da aplicação,
-- gravada na mesma transação do INSERT em partida).
CREATE TABLE partida (
    id INT PRIMARY KEY AUTO_INCREMENT,
    fk_dona INT NOT NULL,
    fk_modo INT NOT NULL,
    data_hora DATETIME NOT NULL,
    resultado VARCHAR(10) NOT NULL,
    atualizado_em DATETIME,
    CONSTRAINT chkResultado CHECK (resultado IN ('vitoria', 'derrota')),
    CONSTRAINT fkPartidaDona FOREIGN KEY (fk_dona) REFERENCES usuario(id),
    CONSTRAINT fkPartidaModo FOREIGN KEY (fk_modo) REFERENCES modo(id)
);

-- N:N entre usuario e partida: cada jogador cadastrado que esteve na partida.
-- lado: se era aliado ou inimigo. Abates e mortes são de cada jogador.
CREATE TABLE participacao (
    fk_usuario INT NOT NULL,
    fk_partida INT NOT NULL,
    lado VARCHAR(10) NOT NULL,
    abates INT NOT NULL DEFAULT 0,
    mortes INT NOT NULL DEFAULT 0,
    CONSTRAINT pfParticipacao PRIMARY KEY (fk_usuario, fk_partida),
    CONSTRAINT chkLado CHECK (lado IN ('aliado', 'inimigo')),
    CONSTRAINT chkAbates CHECK (abates >= 0),
    CONSTRAINT chkMortes CHECK (mortes >= 0),
    CONSTRAINT fkParticipacaoUsuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id),
    CONSTRAINT fkParticipacaoPartida FOREIGN KEY (fk_partida) REFERENCES partida(id)
);

-- Dados iniciais
INSERT INTO modo (nome) VALUES ('Swords'), ('Axe'), ('UHC'), ('SMP');

INSERT INTO nivel (nome, ordem, vitorias_minimas) VALUES
    ('Carvão', 1, 0),
    ('Ferro', 2, 10),
    ('Ouro', 3, 25),
    ('Diamante', 4, 50),
    ('Netherite', 5, 100);

-- Primeiro acesso (sua conta). Depois de criar o usuário, crie o login e o primeiro código:
-- INSERT INTO usuario (nome, cpf) VALUES ('Zanee', '<11-digitos>');
-- INSERT INTO login (fk_usuario, email, senha) SELECT id, '<seu-email>', '<senha-com-hash>' FROM usuario WHERE cpf = '<11-digitos>';
-- INSERT INTO codigo_amigo (codigo) VALUES ('CODIGO01');

-- =====================================================================
-- 1) DML: DADOS DE TESTE
-- Ids gerados em ordem: usuario 1 = Zanee (dona), 2 = Ana, 3 = Bruno,
-- 4 = Carla, 5 = Diego, 6 = Elisa.
-- =====================================================================

-- Usuários (6)
INSERT INTO usuario (nome, cpf) VALUES
    ('Zanee', '12345678901'),
    ('Ana', '98765432100'),
    ('Bruno', '11122233344'),
    ('Carla', '55566677788'),
    ('Diego', '99988877766'),
    ('Elisa', '40040040040');

-- Login (opcional): Zanee, Ana e Carla entram no site. Bruno, Diego e Elisa não têm login.
INSERT INTO login (fk_usuario, email, senha) VALUES
    (1, 'zanee@exemplo.com', 'Pvp!Exemplo7x'),
    (2, 'ana@exemplo.com', 'Lobo#Teste48'),
    (4, 'carla@exemplo.com', 'Mel@Ensaio93');

-- Códigos de amigo (só a dona cria). Quatro já foram usados (1:1 com o usuário), dois estão livres.
INSERT INTO codigo_amigo (codigo, fk_usuario_convidado, usado_em) VALUES
    ('AMIGO01', 2, '2026-10-20 18:00:00'),   -- usado pela Ana
    ('AMIGO02', 3, '2026-10-25 10:30:00'),   -- usado pelo Bruno
    ('AMIGO03', 4, '2026-10-28 15:45:00'),   -- usado pela Carla
    ('AMIGO04', 5, '2026-11-02 09:10:00'),   -- usado pelo Diego
    ('AMIGO05', NULL, NULL),                 -- livre
    ('AMIGO06', NULL, NULL);                 -- livre

-- Partidas da dona (fk_dona = 1). Modos: 1 Swords, 2 Axe, 3 UHC, 4 SMP.
-- Ids: 1 a 12, na ordem abaixo.
INSERT INTO partida (fk_dona, fk_modo, data_hora, resultado) VALUES
    (1, 1, '2026-11-01 20:00:00', 'vitoria'),   -- 1
    (1, 2, '2026-11-02 21:00:00', 'derrota'),   -- 2
    (1, 1, '2026-11-03 19:30:00', 'vitoria'),   -- 3
    (1, 3, '2026-11-04 22:10:00', 'vitoria'),   -- 4
    (1, 4, '2026-11-05 18:00:00', 'derrota'),   -- 5
    (1, 2, '2026-11-07 20:45:00', 'vitoria'),   -- 6
    (1, 1, '2026-11-08 21:15:00', 'derrota'),   -- 7
    (1, 3, '2026-11-10 19:00:00', 'vitoria'),   -- 8
    (1, 4, '2026-11-12 22:30:00', 'vitoria'),   -- 9
    (1, 1, '2026-11-15 20:20:00', 'vitoria'),   -- 10
    (1, 2, '2026-11-18 21:40:00', 'derrota'),   -- 11
    (1, 3, '2026-11-20 20:10:00', 'vitoria');   -- 12

-- Participações (n:n). A dona entra em todas as 12 partidas como aliado.
-- Os outros jogadores entram como aliado ou inimigo, conforme a partida.
INSERT INTO participacao (fk_usuario, fk_partida, lado, abates, mortes) VALUES
    -- Zanee (dona) em todas as partidas
    (1, 1, 'aliado', 5, 2),
    (1, 2, 'aliado', 1, 3),
    (1, 3, 'aliado', 7, 1),
    (1, 4, 'aliado', 4, 2),
    (1, 5, 'aliado', 2, 4),
    (1, 6, 'aliado', 6, 2),
    (1, 7, 'aliado', 3, 3),
    (1, 8, 'aliado', 5, 1),
    (1, 9, 'aliado', 8, 2),
    (1, 10, 'aliado', 6, 1),
    (1, 11, 'aliado', 2, 3),
    (1, 12, 'aliado', 4, 2),
    -- Ana
    (2, 1, 'aliado', 3, 1),
    (2, 3, 'aliado', 2, 2),
    (2, 4, 'inimigo', 1, 3),
    (2, 6, 'aliado', 4, 3),
    (2, 8, 'inimigo', 3, 4),
    (2, 9, 'aliado', 5, 1),
    (2, 11, 'inimigo', 2, 1),
    (2, 12, 'aliado', 1, 2),
    -- Bruno
    (3, 1, 'inimigo', 4, 5),
    (3, 2, 'inimigo', 2, 1),
    (3, 4, 'aliado', 2, 2),
    (3, 5, 'inimigo', 3, 2),
    (3, 8, 'aliado', 1, 2),
    -- Carla
    (4, 2, 'aliado', 3, 2),
    (4, 3, 'inimigo', 5, 2),
    (4, 5, 'aliado', 1, 4),
    (4, 6, 'inimigo', 2, 4),
    (4, 7, 'aliado', 2, 3),
    (4, 10, 'aliado', 4, 1),
    -- Diego
    (5, 7, 'inimigo', 1, 4),
    (5, 9, 'aliado', 2, 2),
    (5, 10, 'inimigo', 2, 5),
    (5, 11, 'aliado', 3, 3),
    (5, 12, 'aliado', 2, 3),
    -- Elisa
    (6, 4, 'inimigo', 3, 4),
    (6, 6, 'inimigo', 1, 1),
    (6, 8, 'inimigo', 4, 3),
    (6, 11, 'aliado', 2, 2);

-- =====================================================================
-- 2) DML: UPDATE E DELETE (com integridade referencial)
-- =====================================================================

-- UPDATE: marca a partida 2 como editada (atualizado_em recebe a data da edição)
UPDATE partida SET atualizado_em = NOW() WHERE id = 2;

-- UPDATE: corrige um abate lançado errado (Zanee na partida 2)
UPDATE participacao SET abates = abates + 1 WHERE fk_usuario = 1 AND fk_partida = 2;

-- DELETE: remove a participação do Bruno na partida 2 (não quebra nenhuma outra tabela)
DELETE FROM participacao WHERE fk_usuario = 3 AND fk_partida = 2;

-- Testes de integridade: estes comandos DEVEM dar erro (chave estrangeira).
-- Usuário 99 não existe:
-- INSERT INTO participacao (fk_usuario, fk_partida, lado) VALUES (99, 1, 'aliado');
-- Partida 99 não existe:
-- INSERT INTO participacao (fk_usuario, fk_partida, lado) VALUES (2, 99, 'aliado');
-- Não é possível apagar a Zanee enquanto ela tiver partidas (sem ON DELETE CASCADE):
-- DELETE FROM usuario WHERE id = 1;

-- =====================================================================
-- 3) DQL: CONFERÊNCIA DAS TABELAS
-- =====================================================================

SELECT * FROM modo;
SELECT * FROM nivel ORDER BY ordem;
SELECT * FROM usuario;
SELECT id, fk_usuario, email FROM login;
SELECT codigo, fk_usuario_convidado, usado_em FROM codigo_amigo;
SELECT * FROM partida ORDER BY data_hora;
SELECT * FROM participacao ORDER BY fk_partida, fk_usuario;

-- =====================================================================
-- 4) DQL: OPERAÇÕES DA API (usadas pelos models Node.js)
-- =====================================================================

-- Cadastro: confere se o código de amigo existe e ainda não foi usado
SELECT id FROM codigo_amigo
WHERE codigo = 'AMIGO05' AND fk_usuario_convidado IS NULL;

-- Login: busca o usuário pela tabela login (JOIN com usuario)
SELECT u.id, u.nome, l.email, u.cpf
FROM login l
JOIN usuario u ON u.id = l.fk_usuario
WHERE l.email = 'zanee@exemplo.com' AND l.senha = 'Pvp!Exemplo7x';

-- Consulta de usuários cadastrados, em ordem alfabética
SELECT id, nome FROM usuario ORDER BY nome;

-- Últimas 10 partidas da dona, da mais recente para a mais antiga
SELECT m.nome AS modo, p.resultado, pa.abates, pa.mortes, p.data_hora
FROM partida p
JOIN modo m ON m.id = p.fk_modo
JOIN participacao pa ON pa.fk_partida = p.id AND pa.fk_usuario = p.fk_dona
WHERE p.fk_dona = 1
ORDER BY p.data_hora DESC
LIMIT 10;

-- =====================================================================
-- 5) DQL: INDICADORES DA DASHBOARD
-- =====================================================================

-- Resumo geral da dona: total de partidas, vitórias e derrotas
SELECT COUNT(*) AS partidas,
       SUM(CASE WHEN resultado = 'vitoria' THEN 1 ELSE 0 END) AS vitorias,
       SUM(CASE WHEN resultado = 'derrota' THEN 1 ELSE 0 END) AS derrotas
FROM partida
WHERE fk_dona = 1;

-- Taxa de vitória geral (em %), com uma casa decimal
SELECT ROUND(
         SUM(CASE WHEN resultado = 'vitoria' THEN 1 ELSE 0 END) * 100 / COUNT(*), 1
       ) AS taxa_vitoria_pct
FROM partida
WHERE fk_dona = 1;

-- K/D: total de abates e de mortes da dona, e a média por partida
SELECT SUM(pa.abates) AS abates,
       SUM(pa.mortes) AS mortes,
       AVG(pa.abates) AS media_abates,
       AVG(pa.mortes) AS media_mortes
FROM participacao pa
JOIN partida p ON p.id = pa.fk_partida
WHERE pa.fk_usuario = 1 AND p.fk_dona = 1;

-- Partidas e vitórias por modo (gráfico de barras), do maior para o menor
SELECT m.nome AS modo,
       COUNT(*) AS partidas,
       SUM(CASE WHEN p.resultado = 'vitoria' THEN 1 ELSE 0 END) AS vitorias
FROM partida p
JOIN modo m ON m.id = p.fk_modo
WHERE p.fk_dona = 1
GROUP BY m.id, m.nome
ORDER BY vitorias DESC;

-- Partidas e vitórias por dia (gráfico de taxa por dia), últimos 7 dias com partida
SELECT DATE_FORMAT(d.dia_data, '%d/%m') AS dia,
       d.partidas,
       d.vitorias
FROM (
    SELECT DATE(p.data_hora) AS dia_data,
           COUNT(*) AS partidas,
           SUM(CASE WHEN p.resultado = 'vitoria' THEN 1 ELSE 0 END) AS vitorias
    FROM partida p
    WHERE p.fk_dona = 1
    GROUP BY DATE(p.data_hora)
) d
ORDER BY d.dia_data DESC
LIMIT 7;

-- Participações por lado (aliado x inimigo) nas partidas da dona
SELECT pa.lado, COUNT(*) AS participacoes
FROM participacao pa
JOIN partida p ON p.id = pa.fk_partida
WHERE p.fk_dona = 1
GROUP BY pa.lado;

-- Jogadores que mais aparecem nas partidas da dona (JOIN + GROUP BY + LIMIT)
SELECT u.nome, COUNT(*) AS partidas_juntas
FROM participacao pa
JOIN usuario u ON u.id = pa.fk_usuario
JOIN partida p ON p.id = pa.fk_partida
WHERE p.fk_dona = 1 AND NOT (pa.fk_usuario = p.fk_dona)
GROUP BY u.id, u.nome
ORDER BY partidas_juntas DESC
LIMIT 3;

-- Nível atual: maior nível cujo mínimo de vitórias a dona já atingiu
SELECT n.nome AS nivel_atual
FROM nivel n
WHERE n.vitorias_minimas <= (
    SELECT COUNT(*) FROM partida WHERE fk_dona = 1 AND resultado = 'vitoria'
)
ORDER BY n.vitorias_minimas DESC
LIMIT 1;

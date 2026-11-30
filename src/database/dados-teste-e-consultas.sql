

CREATE DATABASE pvptracker;
USE pvptracker;

CREATE TABLE usuario (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE
);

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

CREATE TABLE codigo_amigo (
    id INT PRIMARY KEY AUTO_INCREMENT,
    codigo VARCHAR(20) NOT NULL UNIQUE,
    fk_usuario_convidado INT UNIQUE,
    usado_em DATETIME,
    CONSTRAINT fkCodigoUsuario FOREIGN KEY (fk_usuario_convidado) REFERENCES usuario(id)
);

CREATE TABLE modo (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE nivel (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(20) NOT NULL,
    ordem TINYINT NOT NULL UNIQUE,
    vitorias_minimas INT NOT NULL,
    CONSTRAINT chkVitorias CHECK (vitorias_minimas >= 0)
);

CREATE TABLE partida (
    id INT PRIMARY KEY AUTO_INCREMENT,
    fk_dona INT NOT NULL,
    fk_modo INT NOT NULL,
    data_hora DATETIME NOT NULL,
    resultado VARCHAR(10) NOT NULL,
    abates INT NOT NULL DEFAULT 0,
    mortes INT NOT NULL DEFAULT 0,
    atualizado_em DATETIME,
    CONSTRAINT chkResultado CHECK (resultado IN ('vitoria', 'derrota')),
    CONSTRAINT chkAbates CHECK (abates >= 0),
    CONSTRAINT chkMortes CHECK (mortes >= 0),
    CONSTRAINT fkPartidaDona FOREIGN KEY (fk_dona) REFERENCES usuario(id),
    CONSTRAINT fkPartidaModo FOREIGN KEY (fk_modo) REFERENCES modo(id)
);

CREATE TABLE participacao (
    fk_usuario INT NOT NULL,
    fk_partida INT NOT NULL,
    lado VARCHAR(10) NOT NULL,
    CONSTRAINT pfParticipacao PRIMARY KEY (fk_usuario, fk_partida),
    CONSTRAINT chkLado CHECK (lado IN ('aliado', 'inimigo')),
    CONSTRAINT fkParticipacaoUsuario FOREIGN KEY (fk_usuario) REFERENCES usuario(id),
    CONSTRAINT fkParticipacaoPartida FOREIGN KEY (fk_partida) REFERENCES partida(id)
);

INSERT INTO modo (nome) VALUES ('Swords'), ('Axe'), ('UHC'), ('SMP');

INSERT INTO nivel (nome, ordem, vitorias_minimas) VALUES
    ('Carvão', 1, 0),
    ('Ferro', 2, 10),
    ('Ouro', 3, 25),
    ('Diamante', 4, 50),
    ('Netherite', 5, 100);

INSERT INTO usuario (nome, cpf) VALUES
    ('Zanee', '12345678901'),
    ('Ana', '98765432100'),
    ('Bruno', '11122233344'),
    ('Carla', '55566677788'),
    ('Diego', '99988877766'),
    ('Elisa', '40040040040');

INSERT INTO login (fk_usuario, email, senha) VALUES
    (1, 'zanee@gmail.com', 'Teste123!'),
    (2, 'ana@exemplo.com', 'Lobo#Teste48'),
    (4, 'carla@exemplo.com', 'Mel@Ensaio93');

INSERT INTO codigo_amigo (codigo, fk_usuario_convidado, usado_em) VALUES
    ('AMIGO01', 2, '2026-10-20 18:00:00'),   
    ('AMIGO02', 3, '2026-10-25 10:30:00'),   
    ('AMIGO03', 4, '2026-10-28 15:45:00'),   
    ('AMIGO04', 5, '2026-11-02 09:10:00'),   
    ('AMIGO05', NULL, NULL),                 
    ('AMIGO06', NULL, NULL);                 

INSERT INTO partida (fk_dona, fk_modo, data_hora, resultado, abates, mortes) VALUES
    (1, 1, '2026-11-01 20:00:00', 'vitoria', 5, 2),   
    (1, 2, '2026-11-02 21:00:00', 'derrota', 1, 3),   
    (1, 1, '2026-11-03 19:30:00', 'vitoria', 7, 1),   
    (1, 3, '2026-11-04 22:10:00', 'vitoria', 4, 2),   
    (1, 4, '2026-11-05 18:00:00', 'derrota', 2, 4),   
    (1, 2, '2026-11-07 20:45:00', 'vitoria', 6, 2),   
    (1, 1, '2026-11-08 21:15:00', 'derrota', 3, 3),   
    (1, 3, '2026-11-10 19:00:00', 'vitoria', 5, 1),   
    (1, 4, '2026-11-12 22:30:00', 'vitoria', 8, 2),   
    (1, 1, '2026-11-15 20:20:00', 'vitoria', 6, 1),   
    (1, 2, '2026-11-18 21:40:00', 'derrota', 2, 3),   
    (1, 3, '2026-11-20 20:10:00', 'vitoria', 4, 2);   

INSERT INTO participacao (fk_usuario, fk_partida, lado) VALUES
    (1, 1, 'aliado'),
    (1, 2, 'aliado'),
    (1, 3, 'aliado'),
    (1, 4, 'aliado'),
    (1, 5, 'aliado'),
    (1, 6, 'aliado'),
    (1, 7, 'aliado'),
    (1, 8, 'aliado'),
    (1, 9, 'aliado'),
    (1, 10, 'aliado'),
    (1, 11, 'aliado'),
    (1, 12, 'aliado'),
    (2, 1, 'aliado'),
    (2, 3, 'aliado'),
    (2, 4, 'inimigo'),
    (2, 6, 'aliado'),
    (2, 8, 'inimigo'),
    (2, 9, 'aliado'),
    (2, 11, 'inimigo'),
    (2, 12, 'aliado'),
    (3, 1, 'inimigo'),
    (3, 2, 'inimigo'),
    (3, 4, 'aliado'),
    (3, 5, 'inimigo'),
    (3, 8, 'aliado'),
    (4, 2, 'aliado'),
    (4, 3, 'inimigo'),
    (4, 5, 'aliado'),
    (4, 6, 'inimigo'),
    (4, 7, 'aliado'),
    (4, 10, 'aliado'),
    (5, 7, 'inimigo'),
    (5, 9, 'aliado'),
    (5, 10, 'inimigo'),
    (5, 11, 'aliado'),
    (5, 12, 'aliado'),
    (6, 4, 'inimigo'),
    (6, 6, 'inimigo'),
    (6, 8, 'inimigo'),
    (6, 11, 'aliado');

UPDATE partida SET atualizado_em = NOW() WHERE id = 2;

UPDATE partida SET abates = abates + 1 WHERE id = 2;

DELETE FROM participacao WHERE fk_usuario = 3 AND fk_partida = 2;

SELECT * FROM modo;
SELECT * FROM nivel ORDER BY ordem;
SELECT * FROM usuario;
SELECT id, fk_usuario, email FROM login;
SELECT codigo, fk_usuario_convidado, usado_em FROM codigo_amigo;
SELECT * FROM partida ORDER BY data_hora;
SELECT * FROM participacao ORDER BY fk_partida, fk_usuario;

SELECT id FROM codigo_amigo
WHERE codigo = 'AMIGO05' AND fk_usuario_convidado IS NULL;

SELECT u.id, u.nome, l.email, u.cpf
FROM login l
JOIN usuario u ON u.id = l.fk_usuario
WHERE l.email = 'zanee@gmail.com' AND l.senha = 'Teste123!';

SELECT id, nome FROM usuario ORDER BY nome;

SELECT m.nome AS modo, p.resultado, p.abates, p.mortes, p.data_hora
FROM partida p
JOIN modo m ON m.id = p.fk_modo
WHERE p.fk_dona = 1
ORDER BY p.data_hora DESC
LIMIT 10;

SELECT COUNT(*) AS partidas,
       SUM(CASE WHEN resultado = 'vitoria' THEN 1 ELSE 0 END) AS vitorias,
       SUM(CASE WHEN resultado = 'derrota' THEN 1 ELSE 0 END) AS derrotas
FROM partida
WHERE fk_dona = 1;

SELECT ROUND(
         SUM(CASE WHEN resultado = 'vitoria' THEN 1 ELSE 0 END) * 100 / COUNT(*), 1
       ) AS taxa_vitoria_pct
FROM partida
WHERE fk_dona = 1;

SELECT SUM(p.abates) AS abates,
       SUM(p.mortes) AS mortes,
       AVG(p.abates) AS media_abates,
       AVG(p.mortes) AS media_mortes
FROM partida p
WHERE p.fk_dona = 1;

SELECT m.nome AS modo,
       COUNT(*) AS partidas,
       SUM(CASE WHEN p.resultado = 'vitoria' THEN 1 ELSE 0 END) AS vitorias
FROM partida p
JOIN modo m ON m.id = p.fk_modo
WHERE p.fk_dona = 1
GROUP BY m.id, m.nome
ORDER BY vitorias DESC;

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

SELECT pa.lado, COUNT(*) AS participacoes
FROM participacao pa
JOIN partida p ON p.id = pa.fk_partida
WHERE p.fk_dona = 1
GROUP BY pa.lado;

SELECT u.nome, COUNT(*) AS partidas_juntas
FROM participacao pa
JOIN usuario u ON u.id = pa.fk_usuario
JOIN partida p ON p.id = pa.fk_partida
WHERE p.fk_dona = 1 AND NOT (pa.fk_usuario = p.fk_dona)
GROUP BY u.id, u.nome
ORDER BY partidas_juntas DESC
LIMIT 3;

SELECT n.nome AS nivel_atual
FROM nivel n
WHERE n.vitorias_minimas <= (
    SELECT COUNT(*) FROM partida WHERE fk_dona = 1 AND resultado = 'vitoria'
)
ORDER BY n.vitorias_minimas DESC
LIMIT 1;

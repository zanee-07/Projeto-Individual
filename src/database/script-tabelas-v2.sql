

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


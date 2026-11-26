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
-- Abates e mortes são da dona, em cada partida (por isso ficam aqui).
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

-- N:N entre usuario e partida: cada jogador cadastrado que esteve na partida.
-- lado: se era aliado ou inimigo.
CREATE TABLE participacao (
    fk_usuario INT NOT NULL,
    fk_partida INT NOT NULL,
    lado VARCHAR(10) NOT NULL,
    CONSTRAINT pfParticipacao PRIMARY KEY (fk_usuario, fk_partida),
    CONSTRAINT chkLado CHECK (lado IN ('aliado', 'inimigo')),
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

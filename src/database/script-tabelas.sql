

/*
comandos para mysql server
*/

CREATE DATABASE pvptracker;

USE pvptracker;

-- Quem se cadastra no PvP Tracker
CREATE TABLE usuario (
	id INT PRIMARY KEY AUTO_INCREMENT,
	nome VARCHAR(50) NOT NULL,
	email VARCHAR(50) NOT NULL UNIQUE,
	senha VARCHAR(50) NOT NULL,
	cpf CHAR(11) NOT NULL UNIQUE
);

-- Código de amigo de uso único.
-- fk_usuario: quem gerou o código (quem convidou).
-- fk_usuario_usado: quem usou o código no cadastro. NULL = código ainda disponível.
CREATE TABLE codigo_amigo (
	id INT PRIMARY KEY AUTO_INCREMENT,
	codigo VARCHAR(20) NOT NULL UNIQUE,
	fk_usuario INT NOT NULL,
	fk_usuario_usado INT UNIQUE,
	usado_em DATETIME,
	FOREIGN KEY (fk_usuario) REFERENCES usuario(id) ON DELETE CASCADE,
	FOREIGN KEY (fk_usuario_usado) REFERENCES usuario(id) ON DELETE SET NULL
);

-- Modos de jogo (Swords, Axe, UHC e SMP)
CREATE TABLE modo (
	id INT PRIMARY KEY AUTO_INCREMENT,
	nome VARCHAR(20) NOT NULL UNIQUE
);

-- Níveis (Carvão até Netherite). A ordem vai de 1 a 5.
CREATE TABLE nivel (
	id INT PRIMARY KEY AUTO_INCREMENT,
	nome VARCHAR(20) NOT NULL,
	ordem TINYINT NOT NULL UNIQUE,
	vitorias_minimas INT NOT NULL
);

-- Cada partida registrada. Pode ser editada: atualizado_em guarda a última edição.
-- K/D e taxa de vitória são calculados nas consultas, não guardados aqui.
CREATE TABLE partida (
	id INT PRIMARY KEY AUTO_INCREMENT,
	fk_usuario INT NOT NULL,
	fk_modo INT NOT NULL,
	data_hora DATETIME NOT NULL,
	resultado ENUM('vitoria', 'derrota') NOT NULL,
	abates INT NOT NULL DEFAULT 0,
	mortes INT NOT NULL DEFAULT 0,
	atualizado_em DATETIME,
	FOREIGN KEY (fk_usuario) REFERENCES usuario(id) ON DELETE CASCADE,
	FOREIGN KEY (fk_modo) REFERENCES modo(id),
	INDEX idx_partida_usuario_data (fk_usuario, data_hora)
);

-- Dados iniciais
insert into modo (nome) values ('Swords'), ('Axe'), ('UHC'), ('SMP');
insert into nivel (nome, ordem, vitorias_minimas) values
	('Carvão', 1, 0),
	('Ferro', 2, 10),
	('Ouro', 3, 25),
	('Diamante', 4, 50),
	('Netherite', 5, 100);

-- Para criar o primeiro código de amigo, primeiro cadastre um usuário (pelo site)
-- e depois rode, trocando o id e o código:
-- insert into codigo_amigo (codigo, fk_usuario) values ('CODIGO01', 1);

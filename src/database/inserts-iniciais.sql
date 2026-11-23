-- Inserts iniciais do PvP Tracker (rode no banco pvptracker, depois do script-tabelas-v2.sql)
-- Preencha os valores entre < > antes de rodar. Não coloque sua senha real em nenhum lugar público.

USE pvptracker;

-- 1) Modos (só rode se a tabela modo estiver vazia: SELECT * FROM modo;)
INSERT INTO modo (nome) VALUES ('Swords'), ('Axe'), ('UHC'), ('SMP');

-- 2) Níveis (só rode se a tabela nivel estiver vazia: SELECT * FROM nivel;)
INSERT INTO nivel (nome, ordem, vitorias_minimas) VALUES
    ('Carvão', 1, 0),
    ('Ferro', 2, 10),
    ('Ouro', 3, 25),
    ('Diamante', 4, 50),
    ('Netherite', 5, 100);

-- 3) Sua conta (vira o usuário de id 1, se a tabela usuario estiver vazia)
INSERT INTO usuario (nome, cpf) VALUES ('<seu-nome>', '<seu-cpf-11-digitos>');

-- 4) Seu login, ligado à sua conta
INSERT INTO login (fk_usuario, email, senha)
SELECT id, '<seu-email>', '<sua-senha>' FROM usuario WHERE cpf = '<seu-cpf-11-digitos>';

-- 5) Primeiro código de amigo (só você cria códigos)
INSERT INTO codigo_amigo (codigo) VALUES ('CODIGO01');

-- Conferência
SELECT id, nome, cpf FROM usuario;
SELECT fk_usuario, email FROM login;
SELECT id, nome FROM modo;
SELECT codigo, fk_usuario_convidado FROM codigo_amigo;

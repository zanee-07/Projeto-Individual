-- Migração para banco que JÁ EXISTE (criado com a versão antiga do script).
-- Move abates e mortes de participacao para partida. Rode como root, uma vez.
-- Antes, faça um backup:  mysqldump -u root -p pvptracker > backup-pvptracker.sql

USE pvptracker;

-- 1) Remove as regras de checagem de participacao (MySQL 8.0.16 ou superior)
ALTER TABLE participacao
    DROP CHECK chkAbates,
    DROP CHECK chkMortes;

-- 2) Cria as colunas em partida com as mesmas regras
ALTER TABLE partida
    ADD COLUMN abates INT NOT NULL DEFAULT 0,
    ADD COLUMN mortes INT NOT NULL DEFAULT 0,
    ADD CONSTRAINT chkAbates CHECK (abates >= 0),
    ADD CONSTRAINT chkMortes CHECK (mortes >= 0);

-- 3) Copia os valores da dona (a participação dela em cada partida) para partida
UPDATE partida p
JOIN participacao pa ON pa.fk_partida = p.id AND pa.fk_usuario = p.fk_dona
SET p.abates = pa.abates,
    p.mortes = pa.mortes;

-- 4) Remove as colunas antigas de participacao
ALTER TABLE participacao
    DROP COLUMN abates,
    DROP COLUMN mortes;

-- Conferência: deve mostrar as partidas da dona com abates e mortes
SELECT id, resultado, abates, mortes FROM partida ORDER BY id;

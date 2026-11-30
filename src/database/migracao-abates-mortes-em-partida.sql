

USE pvptracker;

ALTER TABLE participacao
    DROP CHECK chkAbates,
    DROP CHECK chkMortes;

ALTER TABLE partida
    ADD COLUMN abates INT NOT NULL DEFAULT 0,
    ADD COLUMN mortes INT NOT NULL DEFAULT 0,
    ADD CONSTRAINT chkAbates CHECK (abates >= 0),
    ADD CONSTRAINT chkMortes CHECK (mortes >= 0);

UPDATE partida p
JOIN participacao pa ON pa.fk_partida = p.id AND pa.fk_usuario = p.fk_dona
SET p.abates = pa.abates,
    p.mortes = pa.mortes;

ALTER TABLE participacao
    DROP COLUMN abates,
    DROP COLUMN mortes;

SELECT id, resultado, abates, mortes FROM partida ORDER BY id;

-- =====================================================================
-- APD3 - (vi) SELECT - item d) Multiplas tabelas + agregacao +
--                             GROUP BY + HAVING
--
-- Objetivo: identificar os locais "criticos", isto e, com pelo menos
-- 2 objetos pendentes (PERDIDO ou ENCONTRADO, ainda nao devolvidos).
-- Para cada local mostra o total de registros, quantos estao pendentes
-- (SUM), a primeira e a ultima ocorrencia (MIN e MAX).
-- Recursos: INNER JOIN, COUNT, SUM, MIN, MAX, GROUP BY, HAVING (SUM).
-- =====================================================================

SELECT
    l.nome                                   AS local,
    l.bloco,
    COUNT(o.id_objeto)                       AS total_objetos,
    SUM(CASE WHEN o.status <> 'DEVOLVIDO'
             THEN 1 ELSE 0 END)              AS pendentes,
    MIN(o.data_ocorrencia)                   AS primeira_ocorrencia,
    MAX(o.data_ocorrencia)                   AS ultima_ocorrencia
FROM local l
INNER JOIN objeto o ON o.id_local = l.id_local
GROUP BY l.id_local, l.nome, l.bloco
HAVING SUM(CASE WHEN o.status <> 'DEVOLVIDO' THEN 1 ELSE 0 END) >= 2
ORDER BY pendentes DESC, l.nome;

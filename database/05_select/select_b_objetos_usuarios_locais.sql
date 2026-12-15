-- =====================================================================
-- APD3 - (vi) SELECT - item b) Consulta envolvendo multiplas tabelas
--
-- Objetivo: relatorio completo das ocorrencias, mostrando quem
-- registrou cada objeto e onde ele foi perdido/encontrado.
-- Recursos: INNER JOIN entre OBJETO, USUARIO e LOCAL.
-- =====================================================================

SELECT
    o.nome            AS objeto,
    o.status,
    o.data_ocorrencia,
    u.nome            AS registrado_por,
    u.email,
    l.nome            AS local,
    l.bloco
FROM objeto o
INNER JOIN usuario u ON u.id_usuario = o.id_usuario
INNER JOIN local   l ON l.id_local   = o.id_local
ORDER BY o.data_ocorrencia, o.nome;

-- =====================================================================
-- APD3 - (vi) SELECT - item c) Multiplas tabelas + operadores especiais
--
-- Objetivo: busca usada pela Central de Achados e Perdidos. Lista os
-- objetos ainda nao devolvidos (IN), ocorridos em outubro/novembro de
-- 2026 (BETWEEN), em locais dos blocos (LIKE 'Bloco%'), indicando
-- quais responsaveis nao tem telefone cadastrado (IS NULL) e por isso
-- precisam ser contatados por e-mail.
-- Recursos: INNER JOIN + IN + BETWEEN + LIKE + IS NULL.
-- =====================================================================

SELECT
    o.nome            AS objeto,
    o.status,
    o.data_ocorrencia,
    l.nome            AS local,
    l.bloco,
    u.nome            AS responsavel,
    CASE WHEN u.telefone IS NULL THEN 'Contatar por e-mail'
         ELSE u.telefone
    END               AS contato
FROM objeto o
INNER JOIN local   l ON l.id_local   = o.id_local
INNER JOIN usuario u ON u.id_usuario = o.id_usuario
WHERE o.status IN ('PERDIDO', 'ENCONTRADO')
  AND o.data_ocorrencia BETWEEN '2026-10-01' AND '2026-11-30'
  AND l.bloco LIKE 'Bloco%'
ORDER BY l.bloco, o.data_ocorrencia;

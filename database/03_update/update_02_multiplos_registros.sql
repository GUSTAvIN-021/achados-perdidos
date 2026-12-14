-- =====================================================================
-- APD3 - (iv) UPDATE - Script 2: atualizacao de MULTIPLOS registros
--
-- Objetivo: regra de guarda da instituicao. Todo objeto ENCONTRADO ha
-- muito tempo (ocorrencia antes de 15/10/2026) e ainda nao devolvido e
-- levado para a "Central de Achados e Perdidos". O campo id_local
-- (chave estrangeira) dos objetos e atualizado em lote.
--
-- Condicao no WHERE: status = 'ENCONTRADO' AND data_ocorrencia < data.
-- Registros afetados com os dados de exemplo: objetos 5, 7, 10 e 13
-- (o objeto 11 ja foi devolvido no Script 1).
--
-- Integridade: como id_local e FK, o SGBD verifica se o novo valor
-- existe em LOCAL. Se a Central nao existisse a subconsulta retornaria
-- NULL e o NOT NULL de id_local bloquearia a atualizacao.
-- =====================================================================

-- Antes
SELECT o.id_objeto, o.nome, o.status, o.data_ocorrencia, l.nome AS local
FROM objeto o
INNER JOIN local l ON l.id_local = o.id_local
WHERE o.status = 'ENCONTRADO'
  AND o.data_ocorrencia < '2026-10-15'
ORDER BY o.id_objeto;

UPDATE objeto
SET id_local = (SELECT id_local
                FROM local
                WHERE nome = 'Central de Achados e Perdidos')
WHERE status = 'ENCONTRADO'
  AND data_ocorrencia < '2026-10-15';

-- Depois: os objetos agora aparecem na Central
SELECT o.id_objeto, o.nome, o.status, o.data_ocorrencia, l.nome AS local
FROM objeto o
INNER JOIN local l ON l.id_local = o.id_local
WHERE l.nome = 'Central de Achados e Perdidos'
ORDER BY o.id_objeto;

-- =====================================================================
-- APD3 - (v) DELETE - Script 2: exclusao de MULTIPLOS registros
--
-- Objetivo: limpeza periodica. Objetos ja DEVOLVIDOS com ocorrencia
-- anterior a 01/10/2026 (encerrados ha mais de 2 meses) sao removidos.
-- Condicao no WHERE: status = 'DEVOLVIDO' AND data_ocorrencia < data.
-- Registros afetados com os dados de exemplo: objetos 1, 2, 3, 4 e 6.
--
-- Integridade: OBJETO nao e referenciada por nenhuma outra tabela,
-- portanto a exclusao nao dispara regras ON DELETE. Usuarios e locais
-- continuam existindo; objetos PERDIDOS e ENCONTRADOS nao sao afetados,
-- e as consultas do diretorio 05_select continuam funcionando.
-- =====================================================================

-- Antes
SELECT id_objeto, nome, status, data_ocorrencia
FROM objeto
WHERE status = 'DEVOLVIDO'
  AND data_ocorrencia < '2026-10-01'
ORDER BY id_objeto;

DELETE FROM objeto
WHERE status = 'DEVOLVIDO'
  AND data_ocorrencia < '2026-10-01';

-- Depois: total de objetos restantes por status
SELECT status, COUNT(*) AS quantidade
FROM objeto
GROUP BY status
ORDER BY status;

-- =====================================================================
-- APD3 - (vi) SELECT - item a) Consulta em uma unica tabela (2/2)
--
-- Objetivo: listar os objetos ainda PERDIDOS, do mais recente para o
-- mais antigo (e por nome em caso de empate), para a pagina inicial
-- do sistema.
-- Recursos: campos especificos, WHERE, ORDER BY com dois campos.
-- =====================================================================

SELECT nome, descricao, data_ocorrencia
FROM objeto
WHERE status = 'PERDIDO'
ORDER BY data_ocorrencia DESC, nome ASC;

-- =====================================================================
-- APD3 - (vi) SELECT - item a) Consulta em uma unica tabela (1/2)
--
-- Objetivo: lista de contatos dos usuarios cadastrados, em ordem
-- alfabetica, para a equipe da Central avisar os responsaveis.
-- Recursos: campos especificos no SELECT + ORDER BY.
-- =====================================================================

SELECT nome, email, matricula, telefone
FROM usuario
ORDER BY nome ASC;

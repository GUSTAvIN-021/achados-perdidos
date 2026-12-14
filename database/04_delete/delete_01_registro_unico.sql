-- =====================================================================
-- APD3 - (v) DELETE - Script 1: exclusao de UM unico registro
--
-- Objetivo: a aluna Sofia Barros (matricula 2026021) pediu a exclusao
-- do seu cadastro. Ela nao registrou nenhum objeto.
-- Referencia no WHERE: matricula (campo UNIQUE, garante 1 registro).
--
-- Integridade (ON DELETE RESTRICT em objeto.id_usuario): a exclusao so
-- e aceita porque nao ha objetos referenciando esse usuario. Se o
-- usuario tivesse objetos (ex.: matricula 2026001), o SGBD recusaria:
--   ERROR: update or delete on table "usuario" violates foreign key
--          constraint "fk_objeto_usuario" on table "objeto"
-- preservando o historico das ocorrencias.
-- =====================================================================

-- Antes: confirma que o usuario existe e nao tem objetos
SELECT u.id_usuario, u.nome, u.matricula,
       (SELECT COUNT(*) FROM objeto o WHERE o.id_usuario = u.id_usuario) AS qtd_objetos
FROM usuario u
WHERE u.matricula = '2026021';

DELETE FROM usuario
WHERE matricula = '2026021';

-- Depois: nenhuma linha deve ser retornada
SELECT id_usuario, nome FROM usuario WHERE matricula = '2026021';

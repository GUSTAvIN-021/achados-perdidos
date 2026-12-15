-- =====================================================================
-- APD3 - Demonstracao das regras ON UPDATE / ON DELETE (opcional)
--
-- Roteiro para a apresentacao. Tudo roda dentro de uma transacao que
-- termina em ROLLBACK, entao a base NAO e alterada.
-- Rode o bloco inteiro de uma vez (no Supabase: SQL Editor > Run).
-- =====================================================================

BEGIN;

-- 1) ON UPDATE CASCADE: o id do local "Biblioteca" muda de 1 para 100.
--    Os objetos que apontavam para 1 passam a apontar para 100.
SELECT id_objeto, nome, id_local FROM objeto WHERE id_local = 1 ORDER BY id_objeto;

UPDATE local SET id_local = 100 WHERE nome = 'Biblioteca';

SELECT id_objeto, nome, id_local FROM objeto WHERE id_local = 100 ORDER BY id_objeto;

-- 2) ON DELETE RESTRICT: tentar excluir um usuario com objetos falha.
--    O bloco DO captura o erro para a transacao poder continuar.
DO $$
BEGIN
    DELETE FROM usuario WHERE matricula = '2026001';
    RAISE NOTICE 'Exclusao aceita (inesperado)';
EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE 'ON DELETE RESTRICT: exclusao bloqueada -> %', SQLERRM;
END $$;

ROLLBACK;   -- desfaz tudo (o id da Biblioteca volta a ser 1)

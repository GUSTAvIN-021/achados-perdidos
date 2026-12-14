-- =====================================================================
-- APD3 - (iv) UPDATE - Script 1: atualizacao de UM unico registro
--
-- Objetivo: registrar a devolucao do "Livro Calculo I" (objeto 11),
-- que estava ENCONTRADO na Biblioteca e foi retirado pela dona.
-- Campos alterados: status e descricao.
-- Referencia no WHERE: chave primaria id_objeto (garante 1 registro).
--
-- Integridade: nenhuma chave e alterada, entao as regras ON UPDATE
-- nao sao acionadas. O CHECK de status continua sendo validado.
-- =====================================================================

-- Antes
SELECT id_objeto, nome, status, descricao FROM objeto WHERE id_objeto = 11;

UPDATE objeto
SET status    = 'DEVOLVIDO',
    descricao = 'Livro do Stewart, volume 1 - devolvido a proprietaria em 2026-12-01'
WHERE id_objeto = 11;

-- Depois
SELECT id_objeto, nome, status, descricao FROM objeto WHERE id_objeto = 11;

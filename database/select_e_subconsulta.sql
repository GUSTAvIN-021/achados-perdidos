-- =====================================================================
-- APD3 - (vi) SELECT - item e) Subconsulta
--
-- Objetivo: listar os usuarios que tem pelo menos um objeto ainda
-- PERDIDO registrado em um local do Bloco A ou do Bloco B, para que a
-- equipe acompanhe esses casos.
-- Recursos: subconsulta correlacionada com EXISTS, contendo outra
-- subconsulta com IN (dados de USUARIO, OBJETO e LOCAL).
-- =====================================================================

SELECT u.nome, u.email, u.telefone
FROM usuario u
WHERE EXISTS (
    SELECT 1
    FROM objeto o
    WHERE o.id_usuario = u.id_usuario
      AND o.status = 'PERDIDO'
      AND o.id_local IN (
          SELECT l.id_local
          FROM local l
          WHERE l.bloco IN ('Bloco A', 'Bloco B')
      )
)
ORDER BY u.nome;

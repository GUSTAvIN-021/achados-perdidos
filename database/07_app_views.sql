-- =====================================================================
-- APD3/APD4 - Views usadas pelo sistema web (pasta web/)
-- Sistema Web de Achados e Perdidos
--
-- Cada view guarda uma das consultas de database/05_select/ para que o
-- site possa executa-la pela API do Supabase (supabase-js nao roda SQL
-- livre). O SQL de cada view e o mesmo do arquivo correspondente, sem
-- o ORDER BY (a ordenacao e pedida pelo site).
--
-- Executar depois de 01 e 02 (no Supabase: SQL Editor > Run).
-- Pode ser executado de novo sem problema (CREATE OR REPLACE).
-- =====================================================================

-- a1) Usuarios em ordem alfabetica (select_a1_usuarios_ordenados.sql)
CREATE OR REPLACE VIEW vw_a1_usuarios_ordenados AS
SELECT nome, email, matricula, telefone
FROM usuario;

-- a2) Objetos ainda PERDIDOS (select_a2_objetos_perdidos_recentes.sql)
CREATE OR REPLACE VIEW vw_a2_objetos_perdidos AS
SELECT nome, descricao, data_ocorrencia
FROM objeto
WHERE status = 'PERDIDO';

-- b) Objeto + usuario + local (select_b_objetos_usuarios_locais.sql)
CREATE OR REPLACE VIEW vw_b_objetos_completo AS
SELECT
    o.id_objeto,
    o.nome            AS objeto,
    o.status,
    o.data_ocorrencia,
    u.nome            AS registrado_por,
    u.email,
    l.nome            AS local,
    l.bloco
FROM objeto o
INNER JOIN usuario u ON u.id_usuario = o.id_usuario
INNER JOIN local   l ON l.id_local   = o.id_local;

-- c) JOIN + IN + BETWEEN + LIKE + IS NULL (select_c_join_operadores_especiais.sql)
CREATE OR REPLACE VIEW vw_c_busca_central AS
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
  AND l.bloco LIKE 'Bloco%';

-- d) COUNT/SUM/MIN/MAX + GROUP BY + HAVING (select_d_agregacao_group_by_having.sql)
CREATE OR REPLACE VIEW vw_d_locais_criticos AS
SELECT
    l.nome                                   AS local,
    l.bloco,
    COUNT(o.id_objeto)                       AS total_objetos,
    SUM(CASE WHEN o.status <> 'DEVOLVIDO'
             THEN 1 ELSE 0 END)              AS pendentes,
    MIN(o.data_ocorrencia)                   AS primeira_ocorrencia,
    MAX(o.data_ocorrencia)                   AS ultima_ocorrencia
FROM local l
INNER JOIN objeto o ON o.id_local = l.id_local
GROUP BY l.id_local, l.nome, l.bloco
HAVING SUM(CASE WHEN o.status <> 'DEVOLVIDO' THEN 1 ELSE 0 END) >= 2;

-- e) Subconsulta EXISTS + IN (select_e_subconsulta.sql)
CREATE OR REPLACE VIEW vw_e_usuarios_perdidos_blocos_ab AS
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
);

-- ---------------------------------------------------------------------
-- Permissoes para a chave publica (anon) do site.
-- Projeto de demonstracao: RLS desabilitado nas 3 tabelas, entao quem
-- tiver a chave publica pode ler e alterar os dados (ver o guia).
-- ---------------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON usuario, local, objeto TO anon, authenticated;
GRANT SELECT ON vw_a1_usuarios_ordenados, vw_a2_objetos_perdidos,
                vw_b_objetos_completo, vw_c_busca_central,
                vw_d_locais_criticos, vw_e_usuarios_perdidos_blocos_ab
             TO anon, authenticated;

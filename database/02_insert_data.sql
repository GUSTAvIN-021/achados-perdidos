-- =====================================================================
-- APD3 - (iii) Script de insercao de dados (INSERT)
-- Sistema Web de Achados e Perdidos
--
-- Executar logo apos 01_create_tables.sql (base vazia).
-- Insere 25 usuarios, 22 locais e 30 objetos (dados ficticios).
-- Os IDs sao gerados automaticamente (IDENTITY) na ordem de insercao,
-- por isso a tabela OBJETO referencia usuarios e locais pelo numero:
-- usuario 1 = primeira linha inserida em USUARIO, e assim por diante.
-- =====================================================================

BEGIN;

-- ---------------------------------------------------------------------
-- USUARIOS (25)
-- 1-15: alunos | 16-17: professores | 18-19: funcionarios sem matricula
-- 20-25: alunos  (21 a 25 ainda nao registraram objetos)
-- ---------------------------------------------------------------------
INSERT INTO usuario (nome, email, matricula, telefone) VALUES
('Ana Souza',          'ana.souza@exemplo.com',          '2026001', '21999990001'),  -- 1
('Pedro Lima',         'pedro.lima@exemplo.com',         '2026002', '21999990002'),  -- 2
('Mariana Costa',      'mariana.costa@exemplo.com',      '2026003', '21999990003'),  -- 3
('Lucas Oliveira',     'lucas.oliveira@exemplo.com',     '2026004', '21999990004'),  -- 4
('Juliana Pereira',    'juliana.pereira@exemplo.com',    '2026005', '21999990005'),  -- 5
('Rafael Santos',      'rafael.santos@exemplo.com',      '2026006', '21999990006'),  -- 6
('Camila Rodrigues',   'camila.rodrigues@exemplo.com',   '2026007', '21999990007'),  -- 7
('Bruno Almeida',      'bruno.almeida@exemplo.com',      '2026008', '21999990008'),  -- 8
('Larissa Ferreira',   'larissa.ferreira@exemplo.com',   '2026009', '21999990009'),  -- 9
('Thiago Carvalho',    'thiago.carvalho@exemplo.com',    '2026010', '21999990010'),  -- 10
('Beatriz Gomes',      'beatriz.gomes@exemplo.com',      '2026011', '21999990011'),  -- 11
('Gabriel Ribeiro',    'gabriel.ribeiro@exemplo.com',    '2026012', '21999990012'),  -- 12
('Fernanda Martins',   'fernanda.martins@exemplo.com',   '2026013', '21999990013'),  -- 13
('Matheus Araujo',     'matheus.araujo@exemplo.com',     '2026014', '21999990014'),  -- 14
('Isabela Barbosa',    'isabela.barbosa@exemplo.com',    '2026015', '21999990015'),  -- 15
('Carlos Mendes',      'carlos.mendes@exemplo.com',      'P1001',   NULL),           -- 16 professor
('Renata Dias',        'renata.dias@exemplo.com',        'P1002',   '21988880002'),  -- 17 professora
('Joao Silva',         'joao.silva@exemplo.com',         NULL,      '21977770001'),  -- 18 seguranca
('Marcia Lopes',       'marcia.lopes@exemplo.com',       NULL,      NULL),           -- 19 limpeza
('Vinicius Rocha',     'vinicius.rocha@exemplo.com',     '2026016', NULL),           -- 20
('Leticia Nunes',      'leticia.nunes@exemplo.com',      '2026017', '21999990017'),  -- 21
('Diego Moreira',      'diego.moreira@exemplo.com',      '2026018', '21999990018'),  -- 22
('Patricia Teixeira',  'patricia.teixeira@exemplo.com',  '2026019', NULL),           -- 23
('Eduardo Cardoso',    'eduardo.cardoso@exemplo.com',    '2026020', '21999990020'),  -- 24
('Sofia Barros',       'sofia.barros@exemplo.com',       '2026021', '21999990021');  -- 25

-- ---------------------------------------------------------------------
-- LOCAIS (22)  -- 20, 21 e 22 ainda nao possuem objetos
-- ---------------------------------------------------------------------
INSERT INTO local (nome, bloco, descricao) VALUES
('Biblioteca',                    'Bloco A',       'Biblioteca principal'),                  -- 1
('Laboratorio 201',               'Bloco B',       'Laboratorio de informatica'),            -- 2
('Cantina',                       'Bloco C',       'Area de alimentacao'),                   -- 3
('Central de Achados e Perdidos', 'Bloco A',       'Sala de guarda dos objetos encontrados'),-- 4
('Sala 101',                      'Bloco A',       'Sala de aula'),                          -- 5
('Sala 102',                      'Bloco A',       'Sala de aula'),                          -- 6
('Auditorio',                     'Bloco D',       'Auditorio para eventos e palestras'),    -- 7
('Laboratorio 202',               'Bloco B',       'Laboratorio de redes'),                  -- 8
('Laboratorio de Eletronica',     'Bloco B',       'Bancadas de circuitos'),                 -- 9
('Quadra Poliesportiva',          'Area Externa',  'Quadra coberta'),                        -- 10
('Estacionamento',                'Area Externa',  'Estacionamento de alunos'),              -- 11
('Secretaria Academica',          'Bloco A',       'Atendimento ao aluno'),                  -- 12
('Sala 301',                      'Bloco C',       'Sala de aula'),                          -- 13
('Sala 302',                      'Bloco C',       'Sala de aula'),                          -- 14
('Banheiro Masculino',            'Bloco B',       'Banheiro do 1o andar'),                  -- 15
('Banheiro Feminino',             'Bloco B',       'Banheiro do 1o andar'),                  -- 16
('Patio Central',                 'Area Externa',  'Area de convivencia'),                   -- 17
('Sala dos Professores',          'Bloco D',       'Uso restrito a docentes'),               -- 18
('Laboratorio de Quimica',        'Bloco D',       'Laboratorio com bancadas e capelas'),    -- 19
('Sala de Estudos',               'Bloco A',       'Sala silenciosa para estudo'),           -- 20
('Reprografia',                   'Bloco C',       'Copias e impressoes'),                   -- 21
('Academia',                      'Area Externa',  'Academia universitaria');                -- 22

-- ---------------------------------------------------------------------
-- OBJETOS (30)
-- id_usuario e id_local seguem a numeracao comentada acima.
-- ---------------------------------------------------------------------
INSERT INTO objeto (nome, descricao, data_ocorrencia, status, id_usuario, id_local) VALUES
('Carregador USB-C',          'Carregador preto, cabo de 1 metro',      '2026-09-02', 'DEVOLVIDO',   1,  1),  -- 1
('Caderno Azul',              'Caderno de matematica, 10 materias',     '2026-09-05', 'DEVOLVIDO',   2,  2),  -- 2
('Garrafa Preta',             'Garrafa de 500ml',                       '2026-09-08', 'DEVOLVIDO',   3,  3),  -- 3
('Fone de ouvido Bluetooth',  'Fone branco com estojo',                 '2026-09-12', 'DEVOLVIDO',   4,  5),  -- 4
('Calculadora cientifica',    'Casio fx-82, com nome na tampa',         '2026-09-20', 'ENCONTRADO', 18,  2),  -- 5
('Guarda-chuva',              'Guarda-chuva preto dobravel',            '2026-09-25', 'DEVOLVIDO',   5,  7),  -- 6
('Carteira marrom',           'Carteira de couro sem documentos',       '2026-10-01', 'ENCONTRADO', 18, 11),  -- 7
('Chave com chaveiro',        'Chave de carro com chaveiro vermelho',   '2026-10-02', 'PERDIDO',     6, 11),  -- 8
('Oculos de grau',            'Armacao preta, estojo azul',             '2026-10-03', 'PERDIDO',    16, 18),  -- 9
('Mochila cinza',             'Mochila com cadernos e estojo',          '2026-10-05', 'ENCONTRADO', 19, 15),  -- 10
('Livro Calculo I',           'Livro do Stewart, volume 1',             '2026-10-07', 'ENCONTRADO',  7,  1),  -- 11
('Pen drive 32GB',            'Pen drive prata da Kingston',            '2026-10-08', 'PERDIDO',     8,  8),  -- 12
('Jaqueta jeans',             'Jaqueta azul tamanho M',                 '2026-10-10', 'ENCONTRADO', 19, 10),  -- 13
('Cracha estudantil',         'Cracha com foto',                        '2026-10-12', 'DEVOLVIDO',   9, 12),  -- 14
('Mouse sem fio',             'Mouse Logitech preto',                   '2026-10-14', 'PERDIDO',    10,  2),  -- 15
('Estojo rosa',               'Estojo com canetas coloridas',           '2026-10-15', 'ENCONTRADO', 11,  5),  -- 16
('Relogio digital',           'Relogio esportivo preto',                '2026-10-18', 'PERDIDO',    12, 10),  -- 17
('Notebook Dell',             'Notebook Inspiron cinza com adesivos',   '2026-10-20', 'PERDIDO',    13,  9),  -- 18
('Garrafa termica',           'Garrafa termica verde de 1 litro',       '2026-10-22', 'ENCONTRADO', 20,  3),  -- 19
('Caderno de anotacoes',      'Caderno espiral com capa preta',         '2026-10-25', 'PERDIDO',    14, 13),  -- 20
('Carregador de notebook',    'Fonte universal 65W',                    '2026-10-27', 'ENCONTRADO', 17,  8),  -- 21
('Bone azul',                 'Bone com logo da atletica',              '2026-10-29', 'PERDIDO',    15, 17),  -- 22
('Jaleco branco',             'Jaleco com nome bordado',                '2026-11-02', 'ENCONTRADO', 16, 19),  -- 23
('Fone com fio',              'Fone intra-auricular branco',            '2026-11-05', 'PERDIDO',     1,  1),  -- 24
('Agenda 2026',               'Agenda de capa vermelha',                '2026-11-08', 'ENCONTRADO',  2, 14),  -- 25
('Celular Samsung',           'Galaxy A54 com capinha transparente',    '2026-11-12', 'DEVOLVIDO',  18,  3),  -- 26
('Pulseira prata',            'Pulseira fina com pingente',             '2026-11-15', 'PERDIDO',     3, 16),  -- 27
('Livro Banco de Dados',      'Livro do Elmasri e Navathe',             '2026-11-18', 'ENCONTRADO', 17,  1),  -- 28
('Calculadora HP',            'HP 12C financeira',                      '2026-11-22', 'PERDIDO',     4,  6),  -- 29
('Cartao do RU',              'Cartao do restaurante universitario',    '2026-11-28', 'PERDIDO',     5,  3);  -- 30

COMMIT;

-- Conferencia rapida (deve retornar 25, 22 e 30):
SELECT
    (SELECT COUNT(*) FROM usuario) AS total_usuarios,
    (SELECT COUNT(*) FROM local)   AS total_locais,
    (SELECT COUNT(*) FROM objeto)  AS total_objetos;

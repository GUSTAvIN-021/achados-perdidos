# Projeto Integrador de Banco de Dados I

## APD1 — Modelagem Conceitual

**Projeto:** Sistema Web de Achados e Perdidos para Ambiente Acadêmico  
**Curso:** Bacharelado em Engenharia da Computação  
**Disciplina:** Banco de Dados I

**Integrantes:**
- Jorge Matheus
- Gustavo Amaral

### 1. Contextualização

Em instituições de ensino, alunos, professores e funcionários podem perder ou encontrar objetos em salas de aula, laboratórios, bibliotecas e demais espaços. A divulgação informal dificulta localizar os responsáveis e acompanhar a devolução dos itens.

O Sistema Web de Achados e Perdidos propõe centralizar os registros de objetos, usuários responsáveis pelos registros e locais de ocorrência.

### 2. Objetivo

Estruturar uma base de dados relacional para organizar objetos perdidos e encontrados no ambiente acadêmico e, posteriormente, integrá-la a uma aplicação web com operações CRUD e consultas.

### 3. Requisitos funcionais

- **RF01:** Cadastrar usuários.
- **RF02:** Cadastrar locais da instituição.
- **RF03:** Cadastrar objetos perdidos ou encontrados, vinculando-os a um usuário e a um local.
- **RF04:** Consultar os objetos cadastrados.
- **RF05:** Editar os dados dos objetos.
- **RF06:** Excluir registros de objetos.
- **RF07:** Pesquisar objetos por nome, local ou status.
- **RF08:** Alterar o status dos objetos entre PERDIDO, ENCONTRADO e DEVOLVIDO.

### 4. Regras de negócio

- **RN01:** Cada usuário, local e objeto possui um identificador único.
- **RN02:** Cada objeto possui um usuário responsável pelo registro.
- **RN03:** Um usuário pode registrar vários objetos.
- **RN04:** Cada objeto está associado a um local da instituição.
- **RN05:** Um local pode estar associado a vários objetos.
- **RN06:** Cada objeto possui um status: PERDIDO, ENCONTRADO ou DEVOLVIDO.
- **RN07:** O e-mail do usuário deve ser único; a matrícula, quando informada, também deve ser única.

### 5. Modelo Entidade-Relacionamento (MER)

O modelo conceitual foi desenvolvido no brModelo e, após a revisão orientada pelo professor, contém três entidades:

- **USUARIO:** `id_usuario` (identificador), `nome`, `email`, `matricula`, `telefone`.
- **LOCAL:** `id_local` (identificador), `nome`, `bloco`, `descricao`.
- **OBJETO:** `id_objeto` (identificador), `nome`, `descricao`, `data_ocorrencia`, `status`.

![MER conceitual corrigido](APD1/MER_Achados_e_Perdidos.png)

### 6. Relacionamentos e cardinalidades

- **USUARIO — REGISTRA — OBJETO:** o sistema associa o registro de cada objeto a um usuário.
- **LOCAL — ACHADO — OBJETO:** o sistema associa cada objeto ao local da ocorrência.

Cardinalidades adotadas:

- **USUARIO (1,1) — REGISTRA — (0,N) OBJETO:** cada objeto é registrado por exatamente um usuário; um usuário pode registrar nenhum ou vários objetos.
- **LOCAL (1,1) — ACHADO — (0,N) OBJETO:** cada objeto está associado a exatamente um local; um local pode ter nenhum ou vários objetos.

Na implementação relacional, essas cardinalidades viram as chaves estrangeiras obrigatórias (`NOT NULL`) `id_usuario` e `id_local` na tabela OBJETO.

### 7. Justificativa da modelagem

A entidade OBJETO representa os registros centrais da solução. USUARIO e LOCAL foram modeladas separadamente para evitar a repetição de informações de responsáveis e espaços físicos em cada objeto. **Alteração em relação à versão inicial:** o MER original tinha quatro entidades (USUARIO, OBJETO, CATEGORIA e LOCAL). Na revisão do modelo, o professor orientou a retirada da entidade CATEGORIA e do seu relacionamento com OBJETO, e aceitou o modelo com três entidades. Essa alteração foi incorporada em todas as etapas seguintes (modelo lógico, scripts SQL e documentação), conforme a orientação de manter a documentação incremental atualizada.

### 8. Tecnologias

- **brModelo:** modelagem conceitual e lógica.
- **PostgreSQL / Supabase:** implementação e consultas ao banco de dados.
- **Visual Studio Code:** edição dos arquivos do projeto.
- **Git e GitHub:** versionamento dos artefatos.
- **HTML, CSS e JavaScript:** tecnologias previstas para o MVP web.

---

## APD2 — Modelo Lógico e Normalização

### 1. Modelo lógico relacional

O modelo lógico foi elaborado a partir do MER corrigido. Ele contém três tabelas relacionadas:

- **USUARIO**(`id_usuario` PK, `nome`, `email`, `matricula`, `telefone`)
- **LOCAL**(`id_local` PK, `nome`, `bloco`, `descricao`)
- **OBJETO**(`id_objeto` PK, `nome`, `descricao`, `data_ocorrencia`, `status`, `id_usuario` FK, `id_local` FK)

As chaves estrangeiras de OBJETO referenciam `USUARIO(id_usuario)` e `LOCAL(id_local)`. No SQL gerado pelo brModelo, as chaves estrangeiras aparecem como `fk_Usuario_id_usuario` e `fk_Local_id_local`; nos scripts PostgreSQL elas foram simplificadas para `id_usuario` e `id_local`.

#### Domínios, tipos previstos e restrições de integridade

| Tabela | Atributo | Domínio / tipo | Chave | Restrições |
|---|---|---|---|---|
| USUARIO | `id_usuario` | Inteiro (gerado automaticamente) | PK | Obrigatório, único |
| USUARIO | `nome` | Texto até 100 caracteres | — | Obrigatório |
| USUARIO | `email` | Texto até 150 caracteres, formato de e-mail | — | Obrigatório, único |
| USUARIO | `matricula` | Texto até 30 caracteres | — | Opcional, único quando informado |
| USUARIO | `telefone` | Texto até 20 caracteres | — | Opcional |
| LOCAL | `id_local` | Inteiro (gerado automaticamente) | PK | Obrigatório, único |
| LOCAL | `nome` | Texto até 100 caracteres | — | Obrigatório; par (`nome`, `bloco`) único |
| LOCAL | `bloco` | Texto até 50 caracteres | — | Opcional |
| LOCAL | `descricao` | Texto até 255 caracteres | — | Opcional |
| OBJETO | `id_objeto` | Inteiro (gerado automaticamente) | PK | Obrigatório, único |
| OBJETO | `nome` | Texto até 100 caracteres | — | Obrigatório |
| OBJETO | `descricao` | Texto até 255 caracteres | — | Opcional |
| OBJETO | `data_ocorrencia` | Data | — | Obrigatório |
| OBJETO | `status` | Texto: {PERDIDO, ENCONTRADO, DEVOLVIDO} | — | Obrigatório; valor padrão PERDIDO |
| OBJETO | `id_usuario` | Inteiro | FK → USUARIO | Obrigatório (cardinalidade 1,1) |
| OBJETO | `id_local` | Inteiro | FK → LOCAL | Obrigatório (cardinalidade 1,1) |

Esses domínios foram implementados no modelo físico da APD3 com os tipos `INTEGER`, `VARCHAR(n)` e `DATE` do PostgreSQL e com as restrições `PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE`, `CHECK` e `DEFAULT`.

![Modelo lógico corrigido](APD2/Lógico_BD.png)

### 2. Primeira Forma Normal (1FN)

Cada atributo foi definido para armazenar um valor individual, sem listas ou grupos repetidos. Considerando o preenchimento atômico dos campos, o modelo atende à 1FN.

### 3. Segunda Forma Normal (2FN)

As tabelas possuem chaves primárias simples. Considerando as dependências funcionais definidas para o projeto, não há dependências parciais de chaves compostas; portanto, o modelo atende à 2FN.

### 4. Terceira Forma Normal (3FN)

As informações dos usuários e locais são mantidas em tabelas próprias. A tabela OBJETO guarda apenas suas informações específicas e as referências aos respectivos registros, evitando repetir nome, e-mail, bloco e descrição do local em cada ocorrência. Sob as regras de negócio estabelecidas, não foram identificadas dependências transitivas que violem a 3FN.

### 5. Justificativa da normalização

A separação entre USUARIO, LOCAL e OBJETO reduz redundâncias e anomalias de atualização, inserção e exclusão, além de facilitar consultas relacionais e a manutenção dos dados.

### 6. Conclusão da APD2

O modelo lógico traduz as entidades e os relacionamentos em tabelas, chaves primárias e estrangeiras. A análise das dependências funcionais previstas indica atendimento à 1FN, 2FN e 3FN.

---

## APD3 — Implementação Física do Banco de Dados (SQL: DDL, DML e DQL)

### 1. Objetivo

Implementar fisicamente, em um SGBD relacional, a base de dados modelada nas APD1 e APD2, aplicando DDL (criação da estrutura), DML (inserção, atualização e exclusão) e DQL (consultas e subconsultas), garantindo a consistência dos dados e as restrições de integridade.

### 2. SGBD escolhido e acesso à base

- **SGBD:** PostgreSQL, hospedado na plataforma **Supabase** (recomendação da disciplina). Os scripts usam apenas SQL padrão do PostgreSQL e também foram testados em um PostgreSQL 16 local.
- **Por que PostgreSQL/Supabase:** suporte completo a chaves estrangeiras com `ON UPDATE`/`ON DELETE`, `CHECK`, `IDENTITY`, subconsultas correlacionadas, além de painel web (SQL Editor e Table Editor) gratuito, sem instalação, e API pronta para a aplicação web opcional (APD4).
- **Como acessar:**
  1. Entrar em <https://supabase.com/dashboard/project/ncopokzwulttymdwutkl> com a conta da equipe (projeto **achados-perdidos**, região South America – São Paulo, integrado ao repositório GUSTAvIN-021/achados-perdidos).
  2. Menu **SQL Editor** → colar o conteúdo de cada script → **Run**.
  3. Menu **Table Editor** para visualizar as tabelas `usuario`, `local` e `objeto`.
  - Menu **Database → Schema Visualizer** mostra as tabelas e as chaves estrangeiras.
  4. Acesso externo (psql, DBeaver, VS Code): usar a *connection string* de **Project Settings → Database**, no formato `postgresql://postgres.<id-do-projeto>:<SENHA>@<host-do-pooler>:6543/postgres`.
- **Credenciais:** senhas, *tokens* e chaves de API **não** são versionados neste repositório, conforme orientação da disciplina. Elas ficam apenas com os integrantes e podem ser repassadas ao professor de forma privada, se necessário. Para uso local, guarde a connection string em uma variável de ambiente (ex.: `DATABASE_URL`) ou em um arquivo `.env`, que está listado no `.gitignore`.

### 3. Organização dos scripts

| Entregável | Arquivo |
|---|---|
| (ii) DDL — criação da estrutura física | [`database/01_create_tables.sql`](../database/01_create_tables.sql) |
| (iii) INSERT — 20+ registros por tabela | [`database/02_insert_data.sql`](../database/02_insert_data.sql) |
| (iv) UPDATE — script 1 (um registro) | [`database/03_update/update_01_registro_unico.sql`](../database/03_update/update_01_registro_unico.sql) |
| (iv) UPDATE — script 2 (vários registros) | [`database/03_update/update_02_multiplos_registros.sql`](../database/03_update/update_02_multiplos_registros.sql) |
| (v) DELETE — script 1 (um registro) | [`database/04_delete/delete_01_registro_unico.sql`](../database/04_delete/delete_01_registro_unico.sql) |
| (v) DELETE — script 2 (vários registros) | [`database/04_delete/delete_02_multiplos_registros.sql`](../database/04_delete/delete_02_multiplos_registros.sql) |
| (vi) SELECT a) uma tabela (1/2) | [`database/05_select/select_a1_usuarios_ordenados.sql`](../database/05_select/select_a1_usuarios_ordenados.sql) |
| (vi) SELECT a) uma tabela (2/2) | [`database/05_select/select_a2_objetos_perdidos_recentes.sql`](../database/05_select/select_a2_objetos_perdidos_recentes.sql) |
| (vi) SELECT b) várias tabelas com JOIN | [`database/05_select/select_b_objetos_usuarios_locais.sql`](../database/05_select/select_b_objetos_usuarios_locais.sql) |
| (vi) SELECT c) JOIN + operadores especiais | [`database/05_select/select_c_join_operadores_especiais.sql`](../database/05_select/select_c_join_operadores_especiais.sql) |
| (vi) SELECT d) JOIN + agregação + GROUP BY + HAVING | [`database/05_select/select_d_agregacao_group_by_having.sql`](../database/05_select/select_d_agregacao_group_by_having.sql) |
| (vi) SELECT e) subconsulta | [`database/05_select/select_e_subconsulta.sql`](../database/05_select/select_e_subconsulta.sql) |
| Demonstração das regras ON UPDATE/ON DELETE (extra, não altera a base) | [`database/06_demo_integridade_referencial.sql`](../database/06_demo_integridade_referencial.sql) |

**Ordem de execução recomendada:** `01` → `02` → consultas `05` (estado inicial) → `03` → `04` → consultas `05` novamente (estado final). O script `01` apaga e recria as tabelas, então pode ser usado para reiniciar a base de testes a qualquer momento.

### 4. Estrutura física da base de dados

#### 4.1 Tabela `usuario`

| Campo | Tipo | Restrições | Justificativa |
|---|---|---|---|
| `id_usuario` | `INTEGER GENERATED BY DEFAULT AS IDENTITY` | `PRIMARY KEY` (`pk_usuario`) | Identificador numérico gerado automaticamente (RN01). |
| `nome` | `VARCHAR(100)` | `NOT NULL` | Todo usuário precisa ser identificado pelo nome. |
| `email` | `VARCHAR(150)` | `NOT NULL`, `UNIQUE`, `CHECK (email LIKE '_%@_%._%')` | Principal meio de contato; não pode repetir (RN07) e precisa ter formato mínimo de e-mail. |
| `matricula` | `VARCHAR(30)` | `UNIQUE`, aceita `NULL` | Alunos e professores têm matrícula única; visitantes e funcionários terceirizados podem não ter (RN07). `VARCHAR` porque pode conter letras (ex.: `P1001`). |
| `telefone` | `VARCHAR(20)` | aceita `NULL` | Contato opcional; texto para não perder zeros à esquerda nem formatação. |

#### 4.2 Tabela `local`

| Campo | Tipo | Restrições | Justificativa |
|---|---|---|---|
| `id_local` | `INTEGER GENERATED BY DEFAULT AS IDENTITY` | `PRIMARY KEY` (`pk_local`) | Identificador único (RN01). |
| `nome` | `VARCHAR(100)` | `NOT NULL` | Nome do espaço físico. |
| `bloco` | `VARCHAR(50)` | — | Bloco ou área (ex.: `Bloco A`, `Area Externa`). |
| `descricao` | `VARCHAR(255)` | — | Detalhes do local. |
| — | — | `UNIQUE (nome, bloco)` (`uq_local_nome_bloco`) | Impede cadastrar o mesmo local duas vezes no mesmo bloco. |

#### 4.3 Tabela `objeto`

| Campo | Tipo | Restrições | Justificativa |
|---|---|---|---|
| `id_objeto` | `INTEGER GENERATED BY DEFAULT AS IDENTITY` | `PRIMARY KEY` (`pk_objeto`) | Identificador único (RN01). |
| `nome` | `VARCHAR(100)` | `NOT NULL` | Nome do objeto. |
| `descricao` | `VARCHAR(255)` | — | Características que ajudam a reconhecer o objeto. |
| `data_ocorrencia` | `DATE` | `NOT NULL` | Data em que o objeto foi perdido/encontrado; usada em filtros e ordenações. |
| `status` | `VARCHAR(20)` | `NOT NULL`, `DEFAULT 'PERDIDO'`, `CHECK (status IN ('PERDIDO','ENCONTRADO','DEVOLVIDO'))` | Garante apenas os três estados válidos (RN06). |
| `id_usuario` | `INTEGER` | `NOT NULL`, `FOREIGN KEY → usuario(id_usuario)` | Todo objeto tem um usuário responsável (RN02, RN03). |
| `id_local` | `INTEGER` | `NOT NULL`, `FOREIGN KEY → local(id_local)` | Todo objeto tem um local de ocorrência (RN04, RN05). |

Também foram criados os índices `idx_objeto_id_usuario` e `idx_objeto_id_local`, pois o PostgreSQL não indexa chaves estrangeiras automaticamente. Eles aceleram os JOINs e a verificação das regras de integridade referencial.

### 5. Regras de integridade referencial (ON UPDATE / ON DELETE)

| Chave estrangeira | ON UPDATE | ON DELETE |
|---|---|---|
| `objeto.id_usuario → usuario.id_usuario` (`fk_objeto_usuario`) | `CASCADE` | `RESTRICT` |
| `objeto.id_local → local.id_local` (`fk_objeto_local`) | `CASCADE` | `RESTRICT` |

**Justificativas:**

- **`ON UPDATE CASCADE`:** se a chave primária de um usuário ou de um local for alterada (por exemplo, numa migração ou renumeração de registros), todos os objetos que a referenciam são atualizados automaticamente pelo SGBD. Assim nenhum objeto fica apontando para um registro inexistente e ninguém precisa atualizar os objetos manualmente. Respondendo à pergunta do enunciado: *ao atualizar uma chave primária referenciada, o SGBD propaga o novo valor para as chaves estrangeiras.*
- **`ON DELETE RESTRICT`:** um usuário ou local que ainda possui objetos registrados **não pode ser excluído**; o SGBD retorna erro de violação de chave estrangeira. Isso preserva o histórico de ocorrências, que é a informação mais importante do sistema (um objeto encontrado continua fisicamente na instituição, mesmo que quem o registrou saia). Para excluir, primeiro é necessário excluir ou transferir os objetos. Respondendo à pergunta do enunciado: *ao excluir um registro referenciado por outras tabelas, o SGBD bloqueia a exclusão.*
- **Alternativas descartadas:**
  - `CASCADE` no `ON DELETE` (presente no SQL gerado pelo brModelo na APD2) apagaria silenciosamente todos os objetos do usuário ou do local, perdendo o histórico. Por isso foi substituído por `RESTRICT` no modelo físico.
  - `SET NULL` não é compatível com as regras de negócio RN02 e RN04, que exigem que todo objeto tenha usuário e local (`NOT NULL`).
  - `NO ACTION` teria efeito praticamente igual ao `RESTRICT` no PostgreSQL (a diferença é apenas o momento da verificação); `RESTRICT` deixa a intenção mais explícita.
- A tabela `objeto` não é referenciada por nenhuma outra tabela, então suas exclusões não disparam regras de integridade referencial.

O script [`06_demo_integridade_referencial.sql`](../database/06_demo_integridade_referencial.sql) demonstra as duas regras na prática (altera o id da Biblioteca de 1 para 100 e mostra os objetos acompanhando a mudança; tenta excluir um usuário com objetos e mostra o erro) e termina com `ROLLBACK`, sem alterar a base.

### 6. Inserção de dados

O script [`02_insert_data.sql`](../database/02_insert_data.sql) insere dados fictícios coerentes com o ambiente acadêmico:

| Tabela | Registros | Observações |
|---|---|---|
| `usuario` | 25 | Alunos, professores (matrícula `P...`) e funcionários sem matrícula; alguns sem telefone (`NULL`); 5 usuários ainda sem objetos. |
| `local` | 22 | Salas, laboratórios, biblioteca, cantina, áreas externas e a Central de Achados e Perdidos; 4 locais sem objetos inicialmente. |
| `objeto` | 30 | Ocorrências entre setembro e novembro de 2026, nos três status. |

As inserções ficam dentro de uma transação (`BEGIN`/`COMMIT`): se alguma linha violar uma restrição, nada é gravado. Ao final, o script mostra a contagem de registros de cada tabela (25, 22 e 30).

### 7. Operações de atualização (UPDATE)

| Script | Objetivo | WHERE | Efeito com os dados de exemplo | Integridade |
|---|---|---|---|---|
| [`update_01_registro_unico.sql`](../database/03_update/update_01_registro_unico.sql) | Registrar a devolução do "Livro Calculo I": altera `status` para `DEVOLVIDO` e a `descricao`. | `id_objeto = 11` (chave primária) | 1 linha | O `CHECK` de status é validado; nenhuma chave é alterada, então o `ON UPDATE` não é acionado. |
| [`update_02_multiplos_registros.sql`](../database/03_update/update_02_multiplos_registros.sql) | Levar para a Central de Achados e Perdidos todo objeto `ENCONTRADO` com ocorrência anterior a 15/10/2026 (atualiza a FK `id_local`). | `status = 'ENCONTRADO' AND data_ocorrencia < '2026-10-15'` | 4 linhas (objetos 5, 7, 10 e 13) | O SGBD verifica se o novo `id_local` existe em `local` (chave estrangeira). |

Cada script mostra os registros **antes** e **depois** da atualização.

### 8. Operações de exclusão (DELETE)

| Script | Objetivo | WHERE | Efeito com os dados de exemplo | Integridade |
|---|---|---|---|---|
| [`delete_01_registro_unico.sql`](../database/04_delete/delete_01_registro_unico.sql) | Excluir o cadastro da aluna Sofia Barros, que pediu a remoção e não registrou objetos. | `matricula = '2026021'` (campo `UNIQUE`) | 1 linha | Aceita porque nenhum objeto referencia esse usuário. Para um usuário com objetos (ex.: `2026001`), o `ON DELETE RESTRICT` bloquearia a exclusão. |
| [`delete_02_multiplos_registros.sql`](../database/04_delete/delete_02_multiplos_registros.sql) | Limpeza periódica: excluir objetos já `DEVOLVIDO`s com ocorrência anterior a 01/10/2026. | `status = 'DEVOLVIDO' AND data_ocorrencia < '2026-10-01'` | 5 linhas (objetos 1, 2, 3, 4 e 6) | `objeto` não é referenciada por outras tabelas; usuários e locais permanecem. |

**Preservação da consistência:** as atualizações e exclusões foram planejadas para não afetar objetos pendentes (`PERDIDO`/`ENCONTRADO`) nem usuários e locais com objetos. Depois de executá-las, as tabelas continuam com 24 usuários, 22 locais e 25 objetos (acima do mínimo de 20), e todas as consultas da seção seguinte continuam retornando resultados.

### 9. Consultas e subconsultas (SELECT)

| Item | Script | Objetivo | Recursos SQL |
|---|---|---|---|
| a) 1/2 | [`select_a1_usuarios_ordenados.sql`](../database/05_select/select_a1_usuarios_ordenados.sql) | Lista de contatos dos usuários em ordem alfabética. | `SELECT` de campos específicos de `usuario`, `ORDER BY nome`. |
| a) 2/2 | [`select_a2_objetos_perdidos_recentes.sql`](../database/05_select/select_a2_objetos_perdidos_recentes.sql) | Objetos ainda perdidos, do mais recente ao mais antigo. | `WHERE`, `ORDER BY data_ocorrencia DESC, nome`. |
| b) | [`select_b_objetos_usuarios_locais.sql`](../database/05_select/select_b_objetos_usuarios_locais.sql) | Relatório completo: objeto, quem registrou e onde. | `INNER JOIN` entre `objeto`, `usuario` e `local`. |
| c) | [`select_c_join_operadores_especiais.sql`](../database/05_select/select_c_join_operadores_especiais.sql) | Objetos pendentes de out./nov. nos blocos, indicando quem deve ser contatado por e-mail por não ter telefone. | `INNER JOIN` + `IN`, `BETWEEN`, `LIKE` e `IS NULL`. |
| d) | [`select_d_agregacao_group_by_having.sql`](../database/05_select/select_d_agregacao_group_by_having.sql) | Locais "críticos", com pelo menos 2 objetos pendentes, com primeira e última ocorrência. | `INNER JOIN`, `COUNT`, `SUM`, `MIN`, `MAX`, `GROUP BY`, `HAVING SUM(...) >= 2`. |
| e) | [`select_e_subconsulta.sql`](../database/05_select/select_e_subconsulta.sql) | Usuários com pelo menos um objeto ainda perdido no Bloco A ou B. | Subconsulta correlacionada com `EXISTS` contendo outra subconsulta com `IN` (dados de `usuario`, `objeto` e `local`). |

### 10. Evidências de implementação e execução

- **Scripts no repositório:** pasta [`database/`](../database/) (links na seção 3).
- **Log de execução completo:** [`docs/APD3/evidencias/execucao_postgresql.txt`](APD3/evidencias/execucao_postgresql.txt) — saída do `psql` executando todos os scripts na ordem recomendada (criação, inserção, consultas, atualizações, exclusões, consultas novamente e a demonstração das regras referenciais), sem erros.
- **Capturas de tela no Supabase:** salvar em `docs/APD3/evidencias/` as imagens do SQL Editor/Table Editor após executar cada script (sugestão de nomes: `01_ddl.png`, `02_insert.png`, `update_01.png`, `update_02.png`, `delete_01.png`, `delete_02.png`, `select_a1.png` … `select_e.png`). As imagens `consulta5.png`, `consulta6.png` e `consulta8.png` são da versão anterior das consultas.

**Resultados esperados (base recém-criada → após UPDATE/DELETE):**

| Consulta | Linhas no estado inicial | Linhas no estado final |
|---|---|---|
| a1 | 25 | 24 |
| a2 | 12 | 12 |
| b | 30 | 25 |
| c | 17 | 18 |
| d | 6 | 4 |
| e | 6 | 6 |

### 11. Conclusão

A base de dados foi implementada em PostgreSQL/Supabase com três tabelas, chaves primárias e estrangeiras, restrições `NOT NULL`, `UNIQUE`, `CHECK` e `DEFAULT`, e regras de integridade referencial `ON UPDATE CASCADE` e `ON DELETE RESTRICT` justificadas pelas regras de negócio. Os scripts de inserção, atualização, exclusão e consulta cobrem todos os itens exigidos na APD3 e foram executados com sucesso, mantendo a base consistente para a apresentação técnica final.

---

## APD4 — Aplicação web (opcional)

A APD4 tornou-se uma atividade opcional. Caso seja desenvolvida, a aplicação web com operações CRUD poderá usar diretamente as tabelas e regras implementadas na APD3, acessando o Supabase sem expor credenciais no repositório.

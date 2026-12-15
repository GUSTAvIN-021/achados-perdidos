// =====================================================================
// Achados e Perdidos - sistema web (HTML + CSS + JS puro + supabase-js)
// Funcionalidades: CRUD de usuario/local/objeto (RF01-RF06), busca
// (RF07), mudanca de status (RF08), consultas da APD3 (05_select) e
// demonstracao das regras ON UPDATE CASCADE / ON DELETE RESTRICT.
// =====================================================================

const cfg = window.APP_CONFIG;
if (!cfg || !cfg.SUPABASE_ANON_KEY || cfg.SUPABASE_ANON_KEY.startsWith("COLE_AQUI")) {
  document.body.innerHTML =
    '<main><h2>Configuração ausente</h2><p>Copie <code>web/config.example.js</code> para ' +
    '<code>web/config.js</code> e preencha a URL e a anon key do Supabase.</p></main>';
  throw new Error("config.js ausente ou incompleto");
}
const db = window.supabase.createClient(cfg.SUPABASE_URL, cfg.SUPABASE_ANON_KEY);

const STATUS = ["PERDIDO", "ENCONTRADO", "DEVOLVIDO"];
let cacheUsuarios = [];
let cacheLocais = [];

// ---------------------------------------------------------------------
// Utilitarios
// ---------------------------------------------------------------------
const $ = (id) => document.getElementById(id);

function esc(v) {
  if (v === null || v === undefined) return '<span class="dica">—</span>';
  return String(v).replace(/[&<>"']/g, (c) =>
    ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
}

function dataBR(iso) {
  if (!iso) return null;
  const [a, m, d] = iso.split("-");
  return `${d}/${m}/${a}`;
}

let timerAviso;
function avisar(msg, tipo = "ok") {
  const el = $("aviso");
  el.textContent = msg;
  el.className = "aviso " + tipo;
  clearTimeout(timerAviso);
  timerAviso = setTimeout(() => el.classList.add("oculto"), 7000);
  window.scrollTo({ top: 0, behavior: "smooth" });
}

// Traduz os erros do PostgreSQL para mensagens amigaveis.
function mensagemErro(err, contexto = "") {
  if (!err) return "";
  const det = (err.message || "") + " " + (err.details || "");
  switch (err.code) {
    case "23503": // foreign_key_violation
      if (contexto === "delete")
        return "Exclusão bloqueada pela regra ON DELETE RESTRICT: este registro ainda tem objetos vinculados. " +
               "Exclua ou mova os objetos antes (o histórico de ocorrências é preservado).";
      return "O usuário ou local informado não existe (violação de chave estrangeira).";
    case "23505": // unique_violation
      if (det.includes("email")) return "Já existe um usuário com este e-mail (RN07).";
      if (det.includes("matricula")) return "Já existe um usuário com esta matrícula (RN07).";
      if (det.includes("nome_bloco")) return "Já existe um local com este nome neste bloco.";
      if (det.includes("pk_")) return "Já existe um registro com este ID.";
      return "Valor duplicado: " + err.message;
    case "23514": // check_violation
      if (det.includes("email")) return "E-mail inválido (precisa ter o formato nome@dominio.ext).";
      if (det.includes("status")) return "Status inválido: use PERDIDO, ENCONTRADO ou DEVOLVIDO (RN06).";
      return "Valor recusado por uma regra CHECK: " + err.message;
    case "23502": // not_null_violation
      return "Preencha todos os campos obrigatórios.";
    case "22P02":
      return "Valor numérico inválido.";
    case "42P01":
    case "PGRST205":
      return "Tabela ou view não encontrada. Rode os scripts 01, 02 e 07 no SQL Editor do Supabase.";
    case "42501":
      return "Sem permissão. Rode o script database/07_app_views.sql (parte de GRANT).";
    default:
      return err.message || String(err);
  }
}

function tabelaHTML(linhas, colunas, extra) {
  if (!linhas.length) return '<p class="dica">Nenhum registro encontrado.</p>';
  const cab = colunas.map((c) => `<th>${c.titulo}</th>`).join("") + (extra ? "<th>Ações</th>" : "");
  const corpo = linhas.map((l) => {
    const tds = colunas.map((c) => `<td>${c.html ? c.html(l) : esc(c.fmt ? c.fmt(l[c.campo]) : l[c.campo])}</td>`).join("");
    return `<tr>${tds}${extra ? `<td>${extra(l)}</td>` : ""}</tr>`;
  }).join("");
  return `<p class="contagem">${linhas.length} registro(s)</p><table><thead><tr>${cab}</tr></thead><tbody>${corpo}</tbody></table>`;
}

// ---------------------------------------------------------------------
// Abas
// ---------------------------------------------------------------------
document.querySelectorAll(".tab").forEach((b) =>
  b.addEventListener("click", () => {
    document.querySelectorAll(".tab").forEach((t) => t.classList.remove("ativo"));
    b.classList.add("ativo");
    document.querySelectorAll(".aba").forEach((a) => a.classList.add("oculto"));
    $("aba-" + b.dataset.aba).classList.remove("oculto");
    carregarAba(b.dataset.aba);
  })
);

async function carregarAba(aba) {
  await carregarApoio();
  if (aba === "objetos") listarObjetos();
  if (aba === "usuarios") listarUsuarios();
  if (aba === "locais") listarLocais();
  if (aba === "integridade") prepararIntegridade();
}

// Usuarios e locais para os <select>
async function carregarApoio() {
  const [u, l] = await Promise.all([
    db.from("usuario").select("id_usuario, nome").order("nome"),
    db.from("local").select("id_local, nome, bloco").order("nome"),
  ]);
  if (u.error || l.error) { avisar(mensagemErro(u.error || l.error), "erro"); return; }
  cacheUsuarios = u.data;
  cacheLocais = l.data;
  const atual = $("busca-local").value;
  $("busca-local").innerHTML = '<option value="">Todos os locais</option>' +
    cacheLocais.map((x) => `<option value="${x.id_local}">${esc(x.nome)}${x.bloco ? " (" + esc(x.bloco) + ")" : ""}</option>`).join("");
  $("busca-local").value = atual;
}

// ---------------------------------------------------------------------
// Formulario generico em <dialog>
// ---------------------------------------------------------------------
let aoSalvar = null;

function abrirDialogo(titulo, campos, valores, salvar) {
  $("dialogo-titulo").textContent = titulo;
  $("dialogo-erro").textContent = "";
  $("dialogo-campos").innerHTML = campos.map((c) => {
    const v = valores[c.nome] ?? c.padrao ?? "";
    const req = c.obrigatorio ? "required" : "";
    let input;
    if (c.tipo === "select") {
      input = `<select name="${c.nome}" ${req}>${c.opcoes.map((o) =>
        `<option value="${esc(o.valor)}" ${String(o.valor) === String(v) ? "selected" : ""}>${esc(o.texto)}</option>`).join("")}</select>`;
    } else if (c.tipo === "textarea") {
      input = `<textarea name="${c.nome}" rows="3" maxlength="${c.max || 255}">${esc(v).replace(/<span[^>]*>—<\/span>/, "")}</textarea>`;
    } else {
      input = `<input name="${c.nome}" type="${c.tipo || "text"}" value="${v === null ? "" : String(v).replace(/"/g, "&quot;")}" ${req} ${c.max ? `maxlength="${c.max}"` : ""}>`;
    }
    return `<label>${c.rotulo}${c.obrigatorio ? " *" : ""}</label>${input}${c.dica ? `<small>${c.dica}</small>` : ""}`;
  }).join("");
  aoSalvar = salvar;
  $("dialogo").showModal();
}

$("dialogo-cancelar").addEventListener("click", () => $("dialogo").close());
$("form-dialogo").addEventListener("submit", async (e) => {
  e.preventDefault();
  const dados = {};
  new FormData(e.target).forEach((v, k) => { dados[k] = v.trim() === "" ? null : v.trim(); });
  const erro = await aoSalvar(dados);
  if (erro) { $("dialogo-erro").textContent = erro; return; }
  $("dialogo").close();
});

// ---------------------------------------------------------------------
// OBJETOS (RF03-RF08)
// ---------------------------------------------------------------------
async function listarObjetos() {
  let q = db.from("objeto")
    .select("id_objeto, nome, descricao, data_ocorrencia, status, id_usuario, id_local, usuario(nome), local(nome, bloco)")
    .order("data_ocorrencia", { ascending: false })
    .order("id_objeto");

  // RF07: pesquisa por nome, local ou status
  const nome = $("busca-nome").value.trim();
  const local = $("busca-local").value;
  const status = $("busca-status").value;
  if (nome) q = q.ilike("nome", `%${nome}%`);
  if (local) q = q.eq("id_local", local);
  if (status) q = q.eq("status", status);

  const { data, error } = await q;
  if (error) { $("tabela-objetos").innerHTML = `<p class="erro">${esc(mensagemErro(error))}</p>`; return; }

  $("tabela-objetos").innerHTML = tabelaHTML(data, [
    { titulo: "ID", campo: "id_objeto" },
    { titulo: "Objeto", campo: "nome" },
    { titulo: "Descrição", campo: "descricao" },
    { titulo: "Data", campo: "data_ocorrencia", fmt: dataBR },
    { titulo: "Status (RF08)", html: (o) =>
        `<select class="status status-${o.status}" data-status-id="${o.id_objeto}">${STATUS.map((s) =>
          `<option ${s === o.status ? "selected" : ""}>${s}</option>`).join("")}</select>` },
    { titulo: "Registrado por", html: (o) => esc(o.usuario?.nome) },
    { titulo: "Local", html: (o) => esc(o.local ? o.local.nome + (o.local.bloco ? " · " + o.local.bloco : "") : null) },
  ], (o) => `<button class="pequeno" data-editar-objeto="${o.id_objeto}">Editar</button>
             <button class="pequeno perigo" data-excluir-objeto="${o.id_objeto}">Excluir</button>`);

  window._objetos = data;
}

$("tabela-objetos").addEventListener("change", async (e) => {
  const id = e.target.dataset.statusId;
  if (!id) return;
  const { error } = await db.from("objeto").update({ status: e.target.value }).eq("id_objeto", id);
  if (error) avisar(mensagemErro(error), "erro");
  else avisar(`Status do objeto ${id} alterado para ${e.target.value}.`);
  listarObjetos();
});

$("tabela-objetos").addEventListener("click", async (e) => {
  const idEd = e.target.dataset.editarObjeto;
  const idEx = e.target.dataset.excluirObjeto;
  if (idEd) formObjeto(window._objetos.find((o) => o.id_objeto == idEd));
  if (idEx) {
    if (!confirm(`Excluir o objeto ${idEx}?`)) return;
    const { error } = await db.from("objeto").delete().eq("id_objeto", idEx);
    if (error) avisar(mensagemErro(error, "delete"), "erro");
    else avisar(`Objeto ${idEx} excluído.`);
    listarObjetos();
  }
});

function formObjeto(obj) {
  const novo = !obj;
  const hoje = new Date().toISOString().slice(0, 10);
  abrirDialogo(novo ? "Novo objeto" : `Editar objeto ${obj.id_objeto}`, [
    { nome: "nome", rotulo: "Nome", obrigatorio: true, max: 100 },
    { nome: "descricao", rotulo: "Descrição", tipo: "textarea", max: 255 },
    { nome: "data_ocorrencia", rotulo: "Data da ocorrência", tipo: "date", obrigatorio: true, padrao: hoje },
    { nome: "status", rotulo: "Status", tipo: "select", opcoes: STATUS.map((s) => ({ valor: s, texto: s })), padrao: "PERDIDO" },
    { nome: "id_usuario", rotulo: "Registrado por (RN02)", tipo: "select", obrigatorio: true,
      opcoes: cacheUsuarios.map((u) => ({ valor: u.id_usuario, texto: `${u.nome} (#${u.id_usuario})` })) },
    { nome: "id_local", rotulo: "Local (RN04)", tipo: "select", obrigatorio: true,
      opcoes: cacheLocais.map((l) => ({ valor: l.id_local, texto: `${l.nome}${l.bloco ? " · " + l.bloco : ""} (#${l.id_local})` })) },
  ], obj || {}, async (d) => {
    const q = novo ? db.from("objeto").insert(d) : db.from("objeto").update(d).eq("id_objeto", obj.id_objeto);
    const { error } = await q;
    if (error) return mensagemErro(error);
    avisar(novo ? "Objeto cadastrado." : `Objeto ${obj.id_objeto} atualizado.`);
    listarObjetos();
  });
}

$("btn-novo-objeto").addEventListener("click", () => formObjeto(null));
$("form-busca").addEventListener("submit", (e) => { e.preventDefault(); listarObjetos(); });
$("btn-limpar-busca").addEventListener("click", () => {
  $("busca-nome").value = ""; $("busca-local").value = ""; $("busca-status").value = "";
  listarObjetos();
});

// ---------------------------------------------------------------------
// USUARIOS (RF01) e LOCAIS (RF02)
// O ID pode ser editado para demonstrar o ON UPDATE CASCADE.
// ---------------------------------------------------------------------
const ENTIDADES = {
  usuario: {
    tabela: "usuario", pk: "id_usuario", titulo: "usuário", alvo: "tabela-usuarios",
    select: "id_usuario, nome, email, matricula, telefone, objeto(count)",
    colunas: [
      { titulo: "ID", campo: "id_usuario" },
      { titulo: "Nome", campo: "nome" },
      { titulo: "E-mail", campo: "email" },
      { titulo: "Matrícula", campo: "matricula" },
      { titulo: "Telefone", campo: "telefone" },
      { titulo: "Objetos", html: (r) => esc(r.objeto?.[0]?.count ?? 0) },
    ],
    campos: [
      { nome: "nome", rotulo: "Nome", obrigatorio: true, max: 100 },
      { nome: "email", rotulo: "E-mail", tipo: "email", obrigatorio: true, max: 150, dica: "Único (RN07)." },
      { nome: "matricula", rotulo: "Matrícula", max: 30, dica: "Opcional, mas única quando informada (RN07)." },
      { nome: "telefone", rotulo: "Telefone", max: 20 },
    ],
  },
  local: {
    tabela: "local", pk: "id_local", titulo: "local", alvo: "tabela-locais",
    select: "id_local, nome, bloco, descricao, objeto(count)",
    colunas: [
      { titulo: "ID", campo: "id_local" },
      { titulo: "Nome", campo: "nome" },
      { titulo: "Bloco", campo: "bloco" },
      { titulo: "Descrição", campo: "descricao" },
      { titulo: "Objetos", html: (r) => esc(r.objeto?.[0]?.count ?? 0) },
    ],
    campos: [
      { nome: "nome", rotulo: "Nome", obrigatorio: true, max: 100 },
      { nome: "bloco", rotulo: "Bloco", max: 50 },
      { nome: "descricao", rotulo: "Descrição", tipo: "textarea", max: 255 },
    ],
  },
};
const cacheEntidade = {};

async function listarEntidade(ent) {
  const E = ENTIDADES[ent];
  const { data, error } = await db.from(E.tabela).select(E.select).order(E.pk);
  if (error) { $(E.alvo).innerHTML = `<p class="erro">${esc(mensagemErro(error))}</p>`; return; }
  cacheEntidade[ent] = data;
  $(E.alvo).innerHTML = tabelaHTML(data, E.colunas, (r) =>
    `<button class="pequeno" data-ent="${ent}" data-editar="${r[E.pk]}">Editar</button>
     <button class="pequeno perigo" data-ent="${ent}" data-excluir="${r[E.pk]}">Excluir</button>`);
}
const listarUsuarios = () => listarEntidade("usuario");
const listarLocais = () => listarEntidade("local");

function formEntidade(ent, reg) {
  const E = ENTIDADES[ent];
  const novo = !reg;
  const campos = novo ? E.campos : [
    { nome: E.pk, rotulo: "ID", tipo: "number", obrigatorio: true,
      dica: "Alterar o ID demonstra o ON UPDATE CASCADE: os objetos vinculados acompanham a mudança." },
    ...E.campos,
  ];
  abrirDialogo(novo ? `Novo ${E.titulo}` : `Editar ${E.titulo} ${reg[E.pk]}`, campos, reg || {}, async (d) => {
    const q = novo ? db.from(E.tabela).insert(d) : db.from(E.tabela).update(d).eq(E.pk, reg[E.pk]);
    const { error } = await q;
    if (error) return mensagemErro(error);
    const Titulo = E.titulo[0].toUpperCase() + E.titulo.slice(1);
    let msg = novo ? `${Titulo} cadastrado.` : `${Titulo} ${reg[E.pk]} atualizado.`;
    if (!novo && String(d[E.pk]) !== String(reg[E.pk]))
      msg += ` ID mudou de ${reg[E.pk]} para ${d[E.pk]}; os objetos vinculados foram atualizados por ON UPDATE CASCADE.`;
    avisar(msg);
    await carregarApoio();
    listarEntidade(ent);
  });
}

async function excluirEntidade(ent, id) {
  const E = ENTIDADES[ent];
  if (!confirm(`Excluir ${E.titulo} ${id}?`)) return;
  const { error } = await db.from(E.tabela).delete().eq(E.pk, id);
  if (error) avisar(mensagemErro(error, "delete"), "erro");
  else { avisar(`${E.titulo[0].toUpperCase() + E.titulo.slice(1)} ${id} excluído.`); await carregarApoio(); }
  listarEntidade(ent);
}

["tabela-usuarios", "tabela-locais"].forEach((alvo) =>
  $(alvo).addEventListener("click", (e) => {
    const { ent, editar, excluir } = e.target.dataset;
    if (editar) formEntidade(ent, cacheEntidade[ent].find((r) => r[ENTIDADES[ent].pk] == editar));
    if (excluir) excluirEntidade(ent, excluir);
  })
);
$("btn-novo-usuario").addEventListener("click", () => formEntidade("usuario", null));
$("btn-novo-local").addEventListener("click", () => formEntidade("local", null));

// ---------------------------------------------------------------------
// CONSULTAS da APD3 (views do script 07_app_views.sql)
// ---------------------------------------------------------------------
const CONSULTAS = [
  { id: "a1", nome: "a1) Usuários em ordem alfabética", view: "vw_a1_usuarios_ordenados",
    arquivo: "select_a1_usuarios_ordenados.sql", recursos: "Uma tabela, campos específicos, ORDER BY",
    ordem: [["nome", true]],
    sql: "SELECT nome, email, matricula, telefone\nFROM usuario\nORDER BY nome ASC;" },
  { id: "a2", nome: "a2) Objetos perdidos recentes", view: "vw_a2_objetos_perdidos",
    arquivo: "select_a2_objetos_perdidos_recentes.sql", recursos: "Uma tabela, WHERE, ORDER BY com dois campos",
    ordem: [["data_ocorrencia", false], ["nome", true]],
    sql: "SELECT nome, descricao, data_ocorrencia\nFROM objeto\nWHERE status = 'PERDIDO'\nORDER BY data_ocorrencia DESC, nome ASC;" },
  { id: "b", nome: "b) Objetos + usuários + locais", view: "vw_b_objetos_completo",
    arquivo: "select_b_objetos_usuarios_locais.sql", recursos: "INNER JOIN entre OBJETO, USUARIO e LOCAL",
    ordem: [["data_ocorrencia", true], ["objeto", true]],
    sql: "SELECT o.nome AS objeto, o.status, o.data_ocorrencia,\n       u.nome AS registrado_por, u.email, l.nome AS local, l.bloco\nFROM objeto o\nINNER JOIN usuario u ON u.id_usuario = o.id_usuario\nINNER JOIN local   l ON l.id_local   = o.id_local\nORDER BY o.data_ocorrencia, o.nome;" },
  { id: "c", nome: "c) JOIN + IN, BETWEEN, LIKE, IS NULL", view: "vw_c_busca_central",
    arquivo: "select_c_join_operadores_especiais.sql", recursos: "INNER JOIN + IN + BETWEEN + LIKE + IS NULL",
    ordem: [["bloco", true], ["data_ocorrencia", true]],
    sql: "SELECT o.nome AS objeto, o.status, o.data_ocorrencia, l.nome AS local, l.bloco,\n       u.nome AS responsavel,\n       CASE WHEN u.telefone IS NULL THEN 'Contatar por e-mail' ELSE u.telefone END AS contato\nFROM objeto o\nINNER JOIN local   l ON l.id_local   = o.id_local\nINNER JOIN usuario u ON u.id_usuario = o.id_usuario\nWHERE o.status IN ('PERDIDO', 'ENCONTRADO')\n  AND o.data_ocorrencia BETWEEN '2026-10-01' AND '2026-11-30'\n  AND l.bloco LIKE 'Bloco%'\nORDER BY l.bloco, o.data_ocorrencia;" },
  { id: "d", nome: "d) Locais críticos (GROUP BY/HAVING)", view: "vw_d_locais_criticos",
    arquivo: "select_d_agregacao_group_by_having.sql", recursos: "INNER JOIN, COUNT, SUM, MIN, MAX, GROUP BY, HAVING",
    ordem: [["pendentes", false], ["local", true]],
    sql: "SELECT l.nome AS local, l.bloco,\n       COUNT(o.id_objeto) AS total_objetos,\n       SUM(CASE WHEN o.status <> 'DEVOLVIDO' THEN 1 ELSE 0 END) AS pendentes,\n       MIN(o.data_ocorrencia) AS primeira_ocorrencia,\n       MAX(o.data_ocorrencia) AS ultima_ocorrencia\nFROM local l\nINNER JOIN objeto o ON o.id_local = l.id_local\nGROUP BY l.id_local, l.nome, l.bloco\nHAVING SUM(CASE WHEN o.status <> 'DEVOLVIDO' THEN 1 ELSE 0 END) >= 2\nORDER BY pendentes DESC, l.nome;" },
  { id: "e", nome: "e) Subconsulta (EXISTS + IN)", view: "vw_e_usuarios_perdidos_blocos_ab",
    arquivo: "select_e_subconsulta.sql", recursos: "Subconsulta correlacionada com EXISTS contendo outra com IN",
    ordem: [["nome", true]],
    sql: "SELECT u.nome, u.email, u.telefone\nFROM usuario u\nWHERE EXISTS (\n    SELECT 1 FROM objeto o\n    WHERE o.id_usuario = u.id_usuario\n      AND o.status = 'PERDIDO'\n      AND o.id_local IN (SELECT l.id_local FROM local l\n                         WHERE l.bloco IN ('Bloco A', 'Bloco B'))\n)\nORDER BY u.nome;" },
];

$("botoes-consultas").innerHTML = CONSULTAS.map((c) => `<button data-consulta="${c.id}">${c.nome}</button>`).join("");
$("botoes-consultas").addEventListener("click", async (e) => {
  const c = CONSULTAS.find((x) => x.id === e.target.dataset.consulta);
  if (!c) return;
  document.querySelectorAll("#botoes-consultas button").forEach((b) => b.classList.toggle("ativo", b === e.target));
  $("consulta-info").innerHTML = `<p><strong>Arquivo:</strong> database/05_select/${c.arquivo}<br><strong>Recursos:</strong> ${c.recursos}</p>`;
  $("consulta-sql").textContent = c.sql;
  $("consulta-sql").classList.remove("oculto");
  $("consulta-resultado").innerHTML = '<p class="dica">Executando...</p>';

  let q = db.from(c.view).select("*");
  c.ordem.forEach(([campo, asc]) => { q = q.order(campo, { ascending: asc }); });
  const { data, error } = await q;
  if (error) { $("consulta-resultado").innerHTML = `<p class="erro">${esc(mensagemErro(error))}</p>`; return; }
  const cols = data.length ? Object.keys(data[0]) : [];
  $("consulta-resultado").innerHTML = tabelaHTML(data, cols.map((k) => ({
    titulo: k, campo: k, fmt: /data|ocorrencia/.test(k) ? dataBR : null,
  })));
});

// ---------------------------------------------------------------------
// INTEGRIDADE: ON UPDATE CASCADE e ON DELETE RESTRICT
// ---------------------------------------------------------------------
function prepararIntegridade() {
  $("cascade-local").innerHTML = cacheLocais.map((l) =>
    `<option value="${l.id_local}">#${l.id_local} · ${esc(l.nome)}${l.bloco ? " (" + esc(l.bloco) + ")" : ""}</option>`).join("");
  $("restrict-usuario").innerHTML = cacheUsuarios.map((u) =>
    `<option value="${u.id_usuario}">#${u.id_usuario} · ${esc(u.nome)}</option>`).join("");
}

async function objetosDoLocal(id) {
  const { data } = await db.from("objeto").select("id_objeto, nome, id_local").eq("id_local", id).order("id_objeto");
  return data || [];
}

$("btn-cascade").addEventListener("click", async () => {
  const antigo = $("cascade-local").value;
  const novo = $("cascade-novo-id").value;
  if (!novo) { $("cascade-resultado").innerHTML = '<p class="erro">Informe o novo ID.</p>'; return; }
  const cols = [{ titulo: "id_objeto", campo: "id_objeto" }, { titulo: "nome", campo: "nome" }, { titulo: "id_local", campo: "id_local" }];
  const antes = await objetosDoLocal(antigo);
  const { error } = await db.from("local").update({ id_local: Number(novo) }).eq("id_local", antigo);
  if (error) { $("cascade-resultado").innerHTML = `<p class="erro">${esc(mensagemErro(error))}</p>`; return; }
  const depois = await objetosDoLocal(novo);
  $("cascade-resultado").innerHTML =
    `<p><strong>SQL:</strong> <code>UPDATE local SET id_local = ${Number(novo)} WHERE id_local = ${Number(antigo)};</code></p>
     <h4>Antes (objetos com id_local = ${esc(antigo)})</h4>${tabelaHTML(antes, cols)}
     <h4>Depois (objetos com id_local = ${esc(novo)})</h4>${tabelaHTML(depois, cols)}
     <p class="dica">Para voltar, escolha o local #${esc(novo)} e informe o ID ${esc(antigo)}.</p>`;
  await carregarApoio();
  prepararIntegridade();
  $("cascade-local").value = novo;
});

$("btn-restrict").addEventListener("click", async () => {
  const id = $("restrict-usuario").value;
  const { count } = await db.from("objeto").select("id_objeto", { count: "exact", head: true }).eq("id_usuario", id);
  const { error } = await db.from("usuario").delete().eq("id_usuario", id);
  const sql = `<p><strong>SQL:</strong> <code>DELETE FROM usuario WHERE id_usuario = ${Number(id)};</code> (usuário com ${count ?? "?"} objeto(s))</p>`;
  if (error) {
    $("restrict-resultado").innerHTML = sql +
      `<p class="erro"><strong>Bloqueado:</strong> ${esc(mensagemErro(error, "delete"))}</p>
       <p class="dica">Erro original do PostgreSQL (${esc(error.code)}): ${esc(error.message)}</p>`;
  } else {
    $("restrict-resultado").innerHTML = sql +
      '<p>Exclusão aceita: este usuário não tinha objetos registrados, então a regra RESTRICT não foi acionada.</p>';
    await carregarApoio();
    prepararIntegridade();
  }
});

// Inicio
carregarAba("objetos");

const state = {
  tables: [],
  table: null,
  rows: [],
  mode: "create",
  editPk: null,
};

const el = {
  nav: document.getElementById("tableNav"),
  title: document.getElementById("tableTitle"),
  subtitle: document.getElementById("tableSubtitle"),
  status: document.getElementById("connectionStatus"),
  username: document.getElementById("dbUsername"),
  password: document.getElementById("dbPassword"),
  dsn: document.getElementById("dbDsn"),
  schema: document.getElementById("dbSchema"),
  connect: document.getElementById("connectBtn"),
  newRow: document.getElementById("newRowBtn"),
  refresh: document.getElementById("refreshBtn"),
  limit: document.getElementById("limitInput"),
  filter: document.getElementById("filterInput"),
  rowCount: document.getElementById("rowCount"),
  message: document.getElementById("operationMessage"),
  table: document.getElementById("dataTable"),
  form: document.getElementById("rowForm"),
  editorTitle: document.getElementById("editorTitle"),
  clearForm: document.getElementById("clearFormBtn"),
  saveCreate: document.getElementById("saveCreateBtn"),
  saveUpdate: document.getElementById("saveUpdateBtn"),
};

async function api(path, options = {}) {
  const response = await fetch(path, {
    ...options,
    headers: {
      "Content-Type": "application/json",
      ...(options.headers || {}),
    },
  });
  const payload = await response.json();
  if (!response.ok || payload.error) {
    throw new Error(payload.error || "Request failed.");
  }
  return payload;
}

function setMessage(text, isError = false) {
  el.message.textContent = text || "";
  el.message.style.color = isError ? "#b42318" : "#115e59";
}

function tableLabel(table) {
  return table ? table.label || table.name : "";
}

function renderNav() {
  el.nav.innerHTML = "";
  state.tables.forEach((table) => {
    const button = document.createElement("button");
    button.className = `table-link${state.table && state.table.name === table.name ? " active" : ""}`;
    button.innerHTML = `<span>${tableLabel(table)}</span><span class="pk-tag">${table.pk.join(", ")}</span>`;
    button.addEventListener("click", () => loadTable(table.name));
    el.nav.appendChild(button);
  });
}

function fieldInput(column, value = "", editing = false) {
  const wrapper = document.createElement("label");
  const pk = state.table.pk.includes(column.name);
  wrapper.dataset.field = column.name;
  const caption = `${column.name}${column.required ? " *" : ""}`;
  let control;
  if (column.choices) {
    control = document.createElement("select");
    const blank = document.createElement("option");
    blank.value = "";
    blank.textContent = column.required ? "Choose..." : "NULL";
    control.appendChild(blank);
    column.choices.forEach((choice) => {
      const option = document.createElement("option");
      option.value = choice;
      option.textContent = choice;
      control.appendChild(option);
    });
  } else if (column.type === "text" && (column.name.includes("address") || column.name.includes("note") || column.name.includes("description") || column.name.includes("review"))) {
    control = document.createElement("textarea");
  } else {
    control = document.createElement("input");
    control.type = column.type === "number" ? "number" : column.type === "date" ? "datetime-local" : "text";
    if (column.type === "number") control.step = "any";
  }
  control.name = column.name;
  control.value = normalizeInputValue(column, value);
  if (editing && pk) control.disabled = true;
  wrapper.append(caption, control);
  if (pk && state.table.sequence) {
    const note = document.createElement("span");
    note.className = "field-note";
    note.textContent = "Primary key. Leave blank on create to use sequence.";
    wrapper.appendChild(note);
  }
  return wrapper;
}

function normalizeInputValue(column, value) {
  if (value === null || value === undefined) return "";
  if (column.type === "date") {
    return String(value).replace(" ", "T").slice(0, 16);
  }
  return String(value);
}

function buildForm(row = null) {
  if (!state.table) return;
  const editing = Boolean(row);
  state.mode = editing ? "edit" : "create";
  state.editPk = editing ? Object.fromEntries(state.table.pk.map((pk) => [pk, row[pk]])) : null;
  el.form.innerHTML = "";
  state.table.columns.forEach((column) => el.form.appendChild(fieldInput(column, row ? row[column.name] : "", editing)));
  el.editorTitle.textContent = editing ? `Editing ${tableLabel(state.table)}` : `New ${tableLabel(state.table)} row`;
  el.saveCreate.disabled = editing;
  el.saveUpdate.disabled = !editing;
  el.clearForm.disabled = false;
}

function readFormValues() {
  const values = {};
  state.table.columns.forEach((column) => {
    const control = el.form.elements[column.name];
    if (!control || control.disabled) return;
    values[column.name] = control.value;
  });
  return values;
}

function renderTable() {
  const filter = el.filter.value.trim().toLowerCase();
  const rows = filter
    ? state.rows.filter((row) => Object.values(row).some((value) => String(value ?? "").toLowerCase().includes(filter)))
    : state.rows;
  const thead = el.table.querySelector("thead");
  const tbody = el.table.querySelector("tbody");
  thead.innerHTML = "";
  tbody.innerHTML = "";
  if (!state.table) {
    tbody.innerHTML = `<tr><td class="empty-state">Choose a table to begin.</td></tr>`;
    return;
  }
  const header = document.createElement("tr");
  header.innerHTML = `<th>Actions</th>${state.table.columns.map((c) => `<th>${c.name}</th>`).join("")}`;
  thead.appendChild(header);
  if (!rows.length) {
    const tr = document.createElement("tr");
    tr.innerHTML = `<td class="empty-state" colspan="${state.table.columns.length + 1}">No rows loaded.</td>`;
    tbody.appendChild(tr);
    return;
  }
  rows.forEach((row) => {
    const tr = document.createElement("tr");
    const actions = document.createElement("td");
    actions.className = "action-cell";
    const edit = document.createElement("button");
    edit.textContent = "Edit";
    edit.addEventListener("click", () => buildForm(row));
    const del = document.createElement("button");
    del.textContent = "Delete";
    del.className = "danger-btn";
    del.addEventListener("click", () => deleteRow(row));
    actions.append(edit, del);
    tr.appendChild(actions);
    state.table.columns.forEach((column) => {
      const td = document.createElement("td");
      td.textContent = row[column.name] ?? "NULL";
      tr.appendChild(td);
    });
    tbody.appendChild(tr);
  });
}

async function loadTable(tableName) {
  const table = state.tables.find((item) => item.name === tableName);
  if (!table) return;
  state.table = table;
  renderNav();
  el.title.textContent = tableLabel(table);
  el.subtitle.textContent = `${table.name} | Primary key: ${table.pk.join(", ")}`;
  setMessage("Loading...");
  try {
    const payload = await api(`/api/tables/${table.name}?limit=${encodeURIComponent(el.limit.value || "50")}`);
    state.rows = payload.rows;
    el.rowCount.textContent = `${payload.rows.length} shown of ${payload.count} rows`;
    setMessage("Loaded");
    buildForm();
    renderTable();
  } catch (error) {
    state.rows = [];
    renderTable();
    setMessage(error.message, true);
  }
}

async function connect() {
  setMessage("Connecting...");
  try {
    const payload = await api("/api/connect", {
      method: "POST",
      body: JSON.stringify({
        username: el.username.value,
        password: el.password.value,
        dsn: el.dsn.value,
        schema: el.schema.value,
      }),
    });
    el.status.textContent = `Connected as ${payload.connected_as} | Schema ${payload.schema}`;
    el.status.classList.add("ok");
    el.newRow.disabled = false;
    el.refresh.disabled = false;
    setMessage("Connection successful");
    if (state.table) await loadTable(state.table.name);
  } catch (error) {
    el.status.textContent = "Connection failed";
    el.status.classList.remove("ok");
    setMessage(error.message, true);
  }
}

async function createRow() {
  if (!state.table) return;
  setMessage("Creating row...");
  try {
    await api(`/api/tables/${state.table.name}`, {
      method: "POST",
      body: JSON.stringify({ values: readFormValues() }),
    });
    setMessage("Row created");
    await loadTable(state.table.name);
  } catch (error) {
    setMessage(error.message, true);
  }
}

async function updateRow() {
  if (!state.table || !state.editPk) return;
  setMessage("Updating row...");
  try {
    await api(`/api/tables/${state.table.name}`, {
      method: "PUT",
      body: JSON.stringify({ pk: state.editPk, values: readFormValues() }),
    });
    setMessage("Row updated");
    await loadTable(state.table.name);
  } catch (error) {
    setMessage(error.message, true);
  }
}

async function deleteRow(row) {
  if (!state.table) return;
  const pk = Object.fromEntries(state.table.pk.map((key) => [key, row[key]]));
  const label = state.table.pk.map((key) => `${key}=${row[key]}`).join(", ");
  if (!confirm(`Delete ${state.table.name} row (${label})?`)) return;
  setMessage("Deleting row...");
  try {
    await api(`/api/tables/${state.table.name}`, {
      method: "DELETE",
      body: JSON.stringify({ pk }),
    });
    setMessage("Row deleted");
    await loadTable(state.table.name);
  } catch (error) {
    setMessage(error.message, true);
  }
}

async function init() {
  const payload = await api("/api/config");
  state.tables = payload.tables;
  el.username.value = payload.config.username || "";
  el.dsn.value = payload.config.dsn || "localhost:1521/XE";
  el.schema.value = payload.config.schema || "HR";
  if (payload.config.has_password) {
    el.status.textContent = "Credentials loaded from environment";
  }
  renderNav();
  renderTable();
}

el.connect.addEventListener("click", connect);
el.newRow.addEventListener("click", () => buildForm());
el.refresh.addEventListener("click", () => state.table && loadTable(state.table.name));
el.limit.addEventListener("change", () => state.table && loadTable(state.table.name));
el.filter.addEventListener("input", renderTable);
el.clearForm.addEventListener("click", () => buildForm());
el.saveCreate.addEventListener("click", createRow);
el.saveUpdate.addEventListener("click", updateRow);

init().catch((error) => setMessage(error.message, true));


// Subagenten aus `heddle subagents --json`: je lebender hc-Sitzung ein Baum
// interner Subagenten (omp `task`, Claude Code Task). Reine Logik ohne
// herdr-/gpui-Importe: Lesen, Status, Alter, Einklappen, Kappen.
//
// Diese Datei liegt wortgleich in mods/fabric, weil Herdr keine
// mod-übergreifenden Importe erlaubt; test/subagents.test.mjs in beiden Mods
// prüft, dass die Fassungen gleich bleiben.

/** Ab wann ein fertiger Subagent nur noch als „N erledigt“ zählt. */
export const SUBAGENT_STALE_MS = 10 * 60 * 1000;
/** Fertige/unklare Subagenten älter als 24 Stunden verschwinden ganz. */
export const SUBAGENT_DROP_MS = 24 * 60 * 60 * 1000;
/** Obergrenze je Sitzung; das CLI kappt genauso, hier nur als Schutz. */
export const SUBAGENT_LIMIT = 50;
/** Zusammenfassung: erste nichtleere Zeile, höchstens so viele Zeichen. */
export const SUBAGENT_SUMMARY_MAX = 120;
/** Geteilter Zustand der eingeklappten Bäume/Knoten (bleibt über Neustarts). */
export const SUBAGENT_COLLAPSED_KEY = "fabric.subagentCollapsed";

const STATUSES = ["running", "done", "failed", "unknown"];

export const SUBAGENT_STATUS_WORDS = {
  running: "läuft",
  done: "fertig",
  failed: "fehlgeschlagen",
  unknown: "unklar",
};

function number(value) {
  if (value == null || value === "") return null;
  const parsed = typeof value === "number" ? value : Number(value);
  return Number.isFinite(parsed) ? parsed : null;
}

function text(value) {
  return typeof value === "string" ? value.trim() : "";
}

/** Status eines Knotens; Unbekanntes wird zu `unknown`, nie zu einem Fehler. */
export function subagentStatus(node) {
  const status = String(node?.status ?? "").toLowerCase();
  return STATUSES.includes(status) ? status : "unknown";
}

export function subagentStatusWord(status) {
  return SUBAGENT_STATUS_WORDS[subagentStatus({ status })] ?? SUBAGENT_STATUS_WORDS.unknown;
}

/** Erste nichtleere Zeile, Leerraum zusammengefasst, auf 120 Zeichen gekappt. */
export function subagentSummary(raw) {
  const value = String(raw ?? "");
  const line = value
    .split(/\r?\n/)
    .map((part) => part.replace(/\s+/g, " ").trim())
    .find(Boolean) ?? "";
  if (!line) return null;
  if (line.length <= SUBAGENT_SUMMARY_MAX) return line;
  return `${line.slice(0, SUBAGENT_SUMMARY_MAX - 1).trimEnd()}…`;
}

function normalizeNode(raw, fallbackId) {
  if (!raw || typeof raw !== "object") return null;
  const name = text(raw.name) || text(raw.id) || "Subagent";
  const children = [];
  const rawChildren = Array.isArray(raw.children) ? raw.children : [];
  for (let index = 0; index < rawChildren.length; index += 1) {
    const child = normalizeNode(rawChildren[index], `${fallbackId}/${index}`);
    if (child) children.push(child);
  }
  return {
    id: text(raw.id) || fallbackId,
    name,
    status: subagentStatus(raw),
    started_at: number(raw.started_at),
    updated_at: number(raw.updated_at),
    ended_at: number(raw.ended_at),
    summary: subagentSummary(raw.summary),
    children,
  };
}

/** Antwort von `heddle subagents --json`; alles Unlesbare ergibt eine leere
    Liste, damit eine ältere CLI die Seitenleiste nicht stört. */
export function parseSubagents(stdout) {
  let data = stdout;
  if (typeof stdout === "string") {
    const raw = stdout.trim();
    if (!raw) return [];
    try {
      data = JSON.parse(raw);
    } catch {
      return [];
    }
  }
  if (!Array.isArray(data)) return [];
  const entries = [];
  for (const raw of data) {
    if (!raw || typeof raw !== "object") continue;
    const session = text(raw.session);
    if (!session) continue;
    const nodes = [];
    const rawNodes = Array.isArray(raw.subagents) ? raw.subagents : [];
    for (let index = 0; index < rawNodes.length; index += 1) {
      const node = normalizeNode(rawNodes[index], `n${index}`);
      if (node) nodes.push(node);
    }
    entries.push({
      ticket: raw.ticket == null || raw.ticket === "" ? null : String(raw.ticket),
      team: text(raw.team) || null,
      agent: text(raw.agent),
      session,
      program: text(raw.program),
      subagents: nodes,
    });
  }
  return entries;
}

/** Alle Knoten eines Baums, auch verschachtelte. */
export function countSubagents(nodes = []) {
  let total = 0;
  for (const node of nodes ?? []) {
    total += 1 + countSubagents(node?.children ?? []);
  }
  return total;
}

/** Eintrag einer Sitzungszeile: erst der Name, dann die Terminal-Adresse.
 *  Das CLI liefert `session` als hc-Namen; ohne hc-Namen fällt es auf die
 *  Adresse zurück (z. B. `t18d`). */
export function subagentEntryFor(entries = [], { session = "", address = "" } = {}) {
  const name = String(session ?? "");
  const id = String(address ?? "");
  if (name) {
    const byName = (entries ?? []).find((entry) => entry?.session === name);
    if (byName) return byName;
  }
  if (id) {
    const byAddress = (entries ?? []).find((entry) => entry?.session === id);
    if (byAddress) return byAddress;
  }
  return null;
}

function ticketKey(ticket) {
  return String(ticket ?? "").trim().toUpperCase();
}

/** Einträge mit Baum für ein Ticket (`T-12`); ohne Ticket oder Baum nichts. */
export function subagentsForTicket(entries = [], ticket = "") {
  const id = ticketKey(ticket);
  if (!id) return [];
  return (entries ?? []).filter((entry) =>
    entry && entry.ticket && ticketKey(entry.ticket) === id
    && Array.isArray(entry.subagents) && entry.subagents.length > 0);
}

function stampOf(node) {
  const stamp = Math.max(number(node?.updated_at) ?? 0, number(node?.ended_at) ?? 0);
  return stamp || number(node?.started_at);
}

function startedOf(node) {
  return number(node?.started_at) ?? number(node?.updated_at) ?? 0;
}

function hasRunning(node) {
  return subagentStatus(node) === "running" || (node?.children ?? []).some(hasRunning);
}

/** Laufende zuerst, dann die neuesten; stabil über Name und Id. */
export function orderSubagents(nodes = []) {
  return [...(nodes ?? [])].sort((a, b) =>
    Number(subagentStatus(b) === "running") - Number(subagentStatus(a) === "running")
    || startedOf(b) - startedOf(a)
    || String(a?.name ?? "").localeCompare(String(b?.name ?? ""))
    || String(a?.id ?? "").localeCompare(String(b?.id ?? "")));
}

/** Kappt je Sitzung: fertige/unklare älter als 24 h fallen weg (außer sie
    tragen noch einen laufenden Nachfahren), höchstens 50 Knoten bleiben. */
export function trimSubagents(nodes = [], {
  now = Date.now(), dropMs = SUBAGENT_DROP_MS, limit = SUBAGENT_LIMIT,
} = {}) {
  const context = { now, dropMs, limit, count: 0 };
  const trimList = (list) => {
    const kept = [];
    for (const node of orderSubagents(list ?? [])) {
      if (context.count >= context.limit) break;
      const status = subagentStatus(node);
      const stamp = stampOf(node);
      const stale = (status === "done" || status === "unknown")
        && Number.isFinite(stamp) && context.now - stamp > context.dropMs;
      if (stale && !hasRunning(node)) continue;
      const children = trimList(node.children ?? []);
      context.count += 1;
      kept.push({ ...node, children });
    }
    return kept;
  };
  return trimList(nodes);
}

/** Alter seit dem Start (Rückfall: letzte Aktualisierung), wie `runtimeText`. */
export function subagentAge(node, now = Date.now()) {
  const started = number(node?.started_at) ?? number(node?.updated_at) ?? number(node?.ended_at);
  if (!Number.isFinite(started) || !Number.isFinite(now) || now < started) return "";
  const minutes = Math.floor((now - started) / 60000);
  if (minutes < 1) return "< 1 min";
  if (minutes < 60) return `${minutes} min`;
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `${hours} h`;
  return `${Math.floor(hours / 24)} T`;
}

/** Fertig oder unklar und seit mehr als 10 Minuten unverändert. */
export function settledSubagent(node, now = Date.now(), staleMs = SUBAGENT_STALE_MS) {
  const status = subagentStatus(node);
  if (status !== "done" && status !== "unknown") return false;
  // Letzte Aktivität zählt, nicht der Start: ein lange laufender Subagent, der
  // gerade fertig wurde, ist noch frisch.
  const stamp = Math.max(number(node?.updated_at) ?? 0, number(node?.ended_at) ?? 0);
  if (!stamp) return false;
  return Number(now) - stamp > staleMs;
}

function settledTooltip(nodes) {
  const names = nodes.map((node) => node?.name).filter(Boolean);
  return `Erledigt: ${names.join(" · ")}`.slice(0, 300);
}

/**
 * Flache Zeilen für die Anzeige. `depth` beginnt bei 0 (die Ebene der direkten
 * Subagenten); der Aufrufer addiert die Einrückung der Elternzeile.
 * Fertige/unklare Kinder älter als 10 Minuten werden zu einer Zeile
 * `N erledigt` zusammengefasst. `collapsed` enthält die vollen Knoten-Ids
 * (`idPrefix` macht sie sitzungsweit eindeutig).
 */
export function subagentTreeRows(nodes = [], {
  now = Date.now(),
  collapsed = [],
  limit = SUBAGENT_LIMIT,
  idPrefix = "",
  staleMs = SUBAGENT_STALE_MS,
} = {}) {
  const hidden = new Set((Array.isArray(collapsed) ? collapsed : []).map(String));
  const rows = [];
  const kept = trimSubagents(nodes, { now, limit });
  const walk = (list, depth, parentId) => {
    for (const node of orderSubagents(list)) {
      if (rows.length >= limit) return;
      if (settledSubagent(node, now, staleMs)) continue;
      const id = `${idPrefix}${node.id}`;
      const children = Array.isArray(node.children) ? node.children : [];
      const hasChildren = children.length > 0;
      const open = !hidden.has(id);
      rows.push({
        kind: "node",
        id,
        name: node.name,
        status: node.status,
        statusWord: subagentStatusWord(node.status),
        age: subagentAge(node, now),
        summary: node.summary,
        depth,
        hasChildren,
        collapsed: hasChildren && !open,
      });
      if (open && hasChildren) walk(children, depth + 1, id);
    }
    const settled = orderSubagents(list).filter((node) => settledSubagent(node, now, staleMs));
    if (settled.length && rows.length < limit) {
      rows.push({
        kind: "settled",
        id: `${idPrefix}${parentId || "~"}#settled`,
        label: `${settled.length} erledigt`,
        count: settled.length,
        depth,
        names: settled.map((node) => node.name),
        tooltip: settledTooltip(settled),
      });
    }
  };
  walk(kept, 0, "");
  return rows;
}

// --- Einklappen (geteilter Zustand) ----------------------------------------

/** Gültige Liste eingeklappter Ids aus dem Shared-State. */
export function subagentCollapsed(raw) {
  return Array.isArray(raw)
    ? [...new Set(raw.filter((id) => typeof id === "string" && id))]
    : [];
}

/** Eine Id ein- oder ausklappen; liefert die neue Liste. */
export function toggleSubagentCollapsed(raw, id) {
  const list = subagentCollapsed(raw);
  return list.includes(id) ? list.filter((entry) => entry !== id) : [...list, id];
}

// --- Läuft überhaupt eine Fabric-Sitzung? -----------------------------------

/** Mindestens ein lebendes Terminal mit heddle-Rolle oder heddle-Namen. Die
    Abfrage läuft nur dann; ohne Sitzung gibt es nichts anzuzeigen. */
export function hasFabricSessions(terminals = []) {
  for (const terminal of terminals ?? []) {
    if (!terminal || typeof terminal !== "object") continue;
    if (terminal.state !== undefined && terminal.state !== "live") continue;
    const labels = terminal.labels && typeof terminal.labels === "object" ? terminal.labels : {};
    const name = String(terminal.name ?? "");
    if (labels["heddle.agent"] || labels["heddle.role"] || /^heddle-/i.test(name)) return true;
  }
  return false;
}

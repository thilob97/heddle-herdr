// Tests der Subagenten-Logik: Lesen, Status, Alter, Einklappen, Kappen.
//   node --test mods/fabric-sidebar/test/*.test.mjs

import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

import {
  SUBAGENT_LIMIT, SUBAGENT_STALE_MS,
  countSubagents, hasFabricSessions, orderSubagents, parseSubagents, settledSubagent,
  subagentAge, subagentCollapsed, subagentEntryFor, subagentStatus, subagentStatusWord, subagentSummary,
  subagentTreeRows, subagentsForTicket,
  toggleSubagentCollapsed, trimSubagents,
} from "../subagents.js";

const NOW = 1_800_000_000_000;
const MIN = 60_000;

const node = (id, name, status, extra = {}) => ({
  id, name, status, started_at: NOW - 5 * MIN, updated_at: NOW - MIN, ended_at: null,
  summary: null, children: [], ...extra,
});

const entry = (session, subagents, extra = {}) => ({
  ticket: "T-12", team: "herdr-app", agent: "zap", session, program: "omp", subagents, ...extra,
});

test("Antwort lesen: Array, Unlesbares und Fremdformen ergeben keinen Fehler", () => {
  const parsed = parseSubagents(JSON.stringify([
    entry("heddle-zap-t-12", [{ id: "ScrollFix", name: "ScrollFix", status: "running" }]),
    { session: "", subagents: [] },
    null,
    "x",
  ]));
  assert.equal(parsed.length, 1);
  assert.equal(parsed[0].session, "heddle-zap-t-12");
  assert.equal(parsed[0].ticket, "T-12");
  assert.equal(parsed[0].subagents[0].status, "running");
  assert.equal(parsed[0].subagents[0].summary, null);
  assert.deepEqual(parseSubagents(""), []);
  assert.deepEqual(parseSubagents("kein json"), []);
  assert.deepEqual(parseSubagents("{}"), []);
  assert.deepEqual(parseSubagents(null), []);
});

test("Knoten: unbekannte Status und fehlende Felder bleiben harmlos", () => {
  const [row] = parseSubagents(JSON.stringify([
    entry("s", [{ id: "A", status: "exploded", children: [{ name: "Kind" }] }]),
  ]));
  assert.equal(subagentStatus(row.subagents[0]), "unknown");
  assert.equal(row.subagents[0].name, "A");
  assert.equal(row.subagents[0].children[0].name, "Kind");
  assert.equal(row.subagents[0].children[0].status, "unknown");
  assert.equal(subagentStatusWord("failed"), "fehlgeschlagen");
  assert.equal(subagentStatusWord("was-auch-immer"), "unklar");
});

test("Zusammenfassung: erste nichtleere Zeile, höchstens 120 Zeichen", () => {
  assert.equal(subagentSummary("\n\n  Erste   Zeile \nzweite"), "Erste Zeile");
  assert.equal(subagentSummary(""), null);
  const long = "x".repeat(200);
  const cut = subagentSummary(long);
  assert.equal(cut.length, 120);
  assert.ok(cut.endsWith("…"));
});

test("Alter: Minuten, Stunden, Tage; ohne Start leer", () => {
  const at = (ms) => ({ started_at: ms });
  assert.equal(subagentAge(at(NOW - 30_000), NOW), "< 1 min");
  assert.equal(subagentAge(at(NOW - 5 * MIN), NOW), "5 min");
  assert.equal(subagentAge(at(NOW - 3 * 60 * MIN), NOW), "3 h");
  assert.equal(subagentAge(at(NOW - 30 * 60 * MIN), NOW), "1 T");
  assert.equal(subagentAge({}, NOW), "");
  assert.equal(subagentAge(at(NOW + MIN), NOW), "");
});

test("Reihenfolge: laufende zuerst, dann die neuesten", () => {
  const list = [
    node("a", "Alt", "done", { started_at: NOW - 60 * MIN }),
    node("b", "Neu", "done", { started_at: NOW - MIN }),
    node("c", "Laeuft", "running", { started_at: NOW - 30 * MIN }),
  ];
  assert.deepEqual(orderSubagents(list).map((row) => row.name), ["Laeuft", "Neu", "Alt"]);
});

test("Sitzungen und Tickets zuordnen, Bäume zählen", () => {
  const tree = [node("A", "A", "running", { children: [node("A/B", "B", "done")] })];
  const entries = [
    entry("heddle-zap-t-12", tree),
    entry("heddle-ada-t-3", [node("C", "C", "done")], { ticket: "T-3", agent: "ada" }),
  ];
  assert.equal(countSubagents(tree), 2);
  assert.equal(subagentEntryFor(entries, { session: "heddle-ada-t-3" }).agent, "ada");
  assert.deepEqual(subagentsForTicket(entries, " t-12 ").map((row) => row.session), ["heddle-zap-t-12"]);
  assert.deepEqual(subagentsForTicket(entries, ""), []);
  assert.deepEqual(subagentsForTicket(entries, "T-99"), []);
});

test("Sitzungszeile trifft den Namen, sonst die Terminal-Adresse", () => {
  // So liefert es das CLI: ohne hc-Namen steht die Adresse in `session`.
  const entries = parseSubagents(JSON.stringify([
    {
      ticket: "T-124", team: "herdr-app", agent: "zap", session: "t18d", program: "omp",
      subagents: [{ id: "A", name: "A", status: "running" }],
    },
    {
      ticket: null, team: "herdr-app", agent: "orchestrator",
      session: "heddle-herdr-app-orchestrator", program: "omp", subagents: [],
    },
  ]));
  assert.equal(subagentEntryFor(entries, { session: "", address: "t18d" }).agent, "zap");
  assert.equal(subagentEntryFor(entries, {
    session: "heddle-herdr-app-orchestrator", address: "t7",
  }).agent, "orchestrator");
  assert.equal(subagentEntryFor(entries, { session: "fehlt", address: "t0" }), null);
  assert.equal(subagentEntryFor([], { session: "x", address: "y" }), null);
});

test("Fertige und unklare sind nach 10 Minuten erledigt, laufende und Fehler nie", () => {
  const old = NOW - SUBAGENT_STALE_MS - MIN;
  assert.equal(settledSubagent(node("a", "A", "done", { updated_at: old, ended_at: old }), NOW), true);
  assert.equal(settledSubagent(node("b", "B", "unknown", { updated_at: old }), NOW), true);
  assert.equal(settledSubagent(node("c", "C", "done", { updated_at: NOW - MIN }), NOW), false);
  assert.equal(settledSubagent(node("d", "D", "running", { updated_at: old }), NOW), false);
  assert.equal(settledSubagent(node("e", "E", "failed", { updated_at: old }), NOW), false);
  assert.equal(settledSubagent(node("g", "G", "done", { updated_at: NOW - MIN, ended_at: old }), NOW), false);
  assert.equal(settledSubagent(node("h", "H", "done", { updated_at: old, ended_at: NOW - MIN }), NOW), false);
  assert.equal(settledSubagent(node("f", "F", "done", { updated_at: null, ended_at: null, started_at: null }), NOW), false);
});

test("Baumzeilen: Einrückung, laufende vor erledigten, „N erledigt“ nach zehn Minuten", () => {
  const old = NOW - SUBAGENT_STALE_MS - MIN;
  const tree = [
    node("A", "Aktiv", "running"),
    node("B", "Frisch", "done", { updated_at: NOW - MIN }),
    node("C", "Alt", "done", { updated_at: old, ended_at: old }),
    node("D", "Nochmal", "done", { updated_at: old, ended_at: old }),
  ];
  const rows = subagentTreeRows(tree, { now: NOW });
  assert.deepEqual(rows.map((row) => [row.kind, row.name ?? row.label, row.depth]), [
    ["node", "Aktiv", 0],
    ["node", "Frisch", 0],
    ["settled", "2 erledigt", 0],
  ]);
  assert.equal(rows[2].count, 2);
  assert.deepEqual(rows[2].names, ["Alt", "Nochmal"]);
});

test("Baumzeilen: Knoten mit Kindern klappen einzeln ein", () => {
  const tree = [
    node("A", "A", "running", { children: [node("A/B", "B", "running", { children: [node("A/B/C", "C", "running")] })] }),
  ];
  const flat = subagentTreeRows(tree, { now: NOW });
  assert.deepEqual(flat.map((row) => [row.name, row.depth, row.collapsed]), [
    ["A", 0, false],
    ["B", 1, false],
    ["C", 2, false],
  ]);
  const closed = subagentTreeRows(tree, { now: NOW, collapsed: ["A/B"] });
  assert.deepEqual(closed.map((row) => [row.name, row.depth, row.collapsed, row.hasChildren]), [
    ["A", 0, false, true],
    ["B", 1, true, true],
  ]);
});

test("Baumzeilen: Sitzungspräfix macht Ids eindeutig, Kappe greift", () => {
  const tree = [node("A", "A", "running", { children: [node("A/B", "B", "running")] })];
  const rows = subagentTreeRows(tree, { now: NOW, idPrefix: "heddle-zap-t-12/" });
  assert.equal(rows[0].id, "heddle-zap-t-12/A");
  assert.equal(rows[1].id, "heddle-zap-t-12/A/B");
  const many = Array.from({ length: SUBAGENT_LIMIT + 10 }, (_, index) =>
    node(`n${index}`, `N${index}`, "running", { started_at: NOW - index * MIN }));
  assert.equal(subagentTreeRows(many, { now: NOW }).length, SUBAGENT_LIMIT);
});

test("Kappen: erledigte älter als 24 Stunden fallen weg, laufende Nachfahren bleiben", () => {
  const old = NOW - 25 * 60 * MIN;
  const tree = [
    node("a", "Alt", "done", { updated_at: old, ended_at: old }),
    node("b", "Alt mit Kind", "done", { updated_at: old, ended_at: old, children: [node("b/c", "Laeuft", "running")] }),
    node("d", "Laeuft", "running"),
    node("e", "Frisch", "done", { started_at: NOW - 2 * MIN, updated_at: NOW - MIN }),
  ];
  assert.deepEqual(trimSubagents(tree, { now: NOW }).map((row) => row.name), [
    "Laeuft", "Frisch", "Alt mit Kind",
  ]);
  const capped = trimSubagents(
    Array.from({ length: SUBAGENT_LIMIT + 5 }, (_, index) => node(`n${index}`, `N${index}`, "running")),
    { now: NOW },
  );
  assert.equal(countSubagents(capped), SUBAGENT_LIMIT);
});

test("Einklappen: Ids bleiben eindeutig und überleben fremde Werte", () => {
  assert.deepEqual(subagentCollapsed(["a", "a", 2, "", null]), ["a"]);
  assert.deepEqual(toggleSubagentCollapsed(["a"], "b"), ["a", "b"]);
  assert.deepEqual(toggleSubagentCollapsed(["a", "b"], "a"), ["b"]);
  assert.deepEqual(subagentCollapsed("kaputt"), []);
});

test("Abfrage nur bei lebender Fabric-Sitzung", () => {
  assert.equal(hasFabricSessions([]), false);
  assert.equal(hasFabricSessions([{ name: "zsh", state: "live", labels: {} }]), false);
  assert.equal(hasFabricSessions([
    { name: "zsh", state: "exited", labels: { "heddle.agent": "zap" } },
  ]), false);
  assert.equal(hasFabricSessions([
    { name: "heddle-orchestrator", state: "live", labels: {} },
  ]), true);
  assert.equal(hasFabricSessions([
    { name: "irgendwas", state: "live", labels: { "heddle.role": "orchestrator" } },
  ]), true);
});

test("Die Fassung in mods/fabric bleibt wortgleich", () => {
  const here = dirname(fileURLToPath(import.meta.url));
  const own = readFileSync(join(here, "..", "subagents.js"), "utf8");
  const peer = readFileSync(join(here, "..", "..", "fabric", "subagents.js"), "utf8");
  assert.equal(peer, own);
});

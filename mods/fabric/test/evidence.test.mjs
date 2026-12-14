// Abnahmekriterien in der Ticketansicht: Argumente, Pipeline-Schritte und die
// Karte aus `heddle criterion list --json` (heddle.evidence/1).
//   node --test mods/fabric/test/

import test from "node:test";
import assert from "node:assert/strict";

import {
  acceptArgs, criteriaEditable, criterionAddArgs, criterionConfirmArgs, evidenceArgs,
  evidenceBlockText, evidenceGate, evidenceView, hasCriteria, pipelineSteps,
} from "../model.js";

const card = (overrides = {}) => ({
  schema: "heddle.evidence/1",
  ticket: "T-1",
  status: "review",
  head: "9f2c1ab4e0d3",
  tree_dirty: false,
  closed: false,
  acceptable: false,
  blocked_by: [{ reason: "criterion", criterion: "AC-3", state: "open", text: "AC-3 offen (nicht bestätigt)" }],
  criteria: [
    { id: "AC-1", text: "Tests grün", kind: "step", step: "test", rev: 1, state: "met", reason: "Schritt grün",
      evidence: { run: 3, head: "9f2c1ab4e0d3", step_state: "pass", exit: 0, duration_ms: 812 } },
    { id: "AC-2", text: "Formatiert", kind: "step", step: "format", rev: 1, state: "stale", reason: "Lauf auf anderem HEAD",
      evidence: { run: 2, head: "41be0c7aaaa", step_state: "pass", exit: 0 } },
    { id: "AC-3", text: "Druck lesbar", kind: "manual", step: null, rev: 1, state: "open", reason: "nicht bestätigt", evidence: null },
  ],
  ...overrides,
});

test("Argumente für criterion und accept", () => {
  assert.deepEqual(evidenceArgs("T-1"), ["criterion", "list", "T-1", "--json"]);
  assert.deepEqual(criterionAddArgs("T-1", "  Tests grün ", { step: "test" }),
    ["criterion", "add", "T-1", "--from=mensch", "--step=test", "--", "Tests grün"]);
  assert.deepEqual(criterionAddArgs("T-1", "-- mit Strich"),
    ["criterion", "add", "T-1", "--from=mensch", "--manual", "--", "-- mit Strich"]);
  assert.deepEqual(criterionConfirmArgs("T-1", "AC-3", " Probedruck "),
    ["criterion", "confirm", "T-1", "AC-3", "--note=Probedruck", "--from=mensch"]);
  assert.deepEqual(acceptArgs("T-1", { force: true, reason: " Logs später " }),
    ["accept", "T-1", "--force", "--reason=Logs später"]);
  assert.deepEqual(acceptArgs("T-1", { prOnly: true, force: true, reason: "PR zuerst" }),
    ["accept", "T-1", "--pr-only", "--force", "--reason=PR zuerst"]);
  // Ohne Grund erzwingt die Oberfläche nichts.
  assert.deepEqual(acceptArgs("T-1", { force: true, reason: "  " }), ["accept", "T-1"]);
});

test("hasCriteria und criteriaEditable", () => {
  assert.equal(hasCriteria({ criteria: [{ id: "AC-1" }] }), true);
  assert.equal(hasCriteria({ criteria: [] }), false);
  assert.equal(hasCriteria({}), false);
  assert.equal(criteriaEditable("draft"), true);
  assert.equal(criteriaEditable("todo"), true);
  assert.equal(criteriaEditable("doing"), false);
  assert.equal(criteriaEditable("review"), false);
});

test("pipelineSteps liest Namen ohne Doppelte", () => {
  const text = JSON.stringify({ steps: [{ name: "test", run: "go test" }, { name: "lint" }, { name: "test" }, { run: "x" }] });
  assert.deepEqual(pipelineSteps(text).map((step) => step.name), ["test", "lint"]);
  assert.deepEqual(pipelineSteps("kein json"), []);
  assert.deepEqual(pipelineSteps(JSON.stringify({})), []);
});

test("evidenceView: Zustände, Belege und Bestätigen", () => {
  const view = evidenceView(card(), "review");
  assert.equal(view.total, 3);
  assert.equal(view.met, 1);
  assert.equal(view.head, "9f2c1ab");
  assert.equal(view.acceptable, false);
  assert.deepEqual(view.rows.map((row) => [row.id, row.word, row.tone]), [
    ["AC-1", "erfüllt", "done"], ["AC-2", "veraltet", "working"], ["AC-3", "offen", "blocked"],
  ]);
  assert.equal(view.rows[0].proof, "Lauf #3 · exit 0");
  assert.equal(view.rows[1].proof, "Lauf #2 · exit 0 · @ 41be0c7");
  assert.equal(view.rows[2].proof, "noch nicht bestätigt");
  assert.deepEqual(view.rows.map((row) => row.canConfirm), [false, false, true]);
  assert.equal(view.summary, "Abnahme blockiert: AC-3 offen.");
  assert.deepEqual(evidenceGate(view), { blocked: true, reasons: ["AC-3 offen"] });
});

test("evidenceView: verfehlt nennt den Grund, bestätigt nennt die Person", () => {
  const view = evidenceView(card({
    acceptable: true,
    blocked_by: [],
    criteria: [
      { id: "AC-1", text: "Tests", kind: "step", step: "test", state: "missed", reason: "Prüfkommando weicht vom festgelegten ab",
        evidence: { run: 4, head: "aaa", step_state: "pass", exit: 0 } },
      { id: "AC-3", text: "Druck", kind: "manual", state: "met", reason: "bestätigt: mensch",
        evidence: { confirmed_by: "mensch", head: "9f2c1ab4e0d3", note: "Probedruck" } },
    ],
  }));
  assert.equal(view.rows[0].proof, "Lauf #4 · exit 0 · Kommando geändert");
  assert.equal(view.rows[0].reason, "Prüfkommando weicht vom festgelegten ab");
  assert.equal(view.rows[1].proof, "bestätigt von mensch");
  assert.equal(view.rows[1].canConfirm, false);
  assert.equal(view.summary, "Alle Kriterien belegt.");
  assert.deepEqual(evidenceGate(view), { blocked: false, reasons: [] });
});

test("evidenceView: ohne Worktree kein Bestätigen, abgeschlossen blockiert nichts", () => {
  const early = evidenceView(card({
    head: null,
    blocked_by: [{ reason: "no_worktree", text: "noch kein Worktree" },
      { reason: "criterion", criterion: "AC-3", state: "open", text: "AC-3 offen" }],
  }), "todo");
  assert.equal(early.noWorktree, true);
  assert.equal(early.rows[2].canConfirm, false);
  assert.equal(early.summary, "Abnahme blockiert: noch kein Worktree, AC-3 offen.");

  const done = evidenceView(card({ closed: true }), "done");
  assert.equal(done.closed, true);
  assert.equal(done.acceptable, true);
  assert.deepEqual(done.blocked, []);
  assert.equal(done.rows[0].proof, "Schritt test");
  assert.equal(done.rows[2].proof, "manuell");
  assert.equal(done.rows.some((row) => row.canConfirm), false);
  assert.deepEqual(evidenceGate(done), { blocked: false, reasons: [] });
});

test("evidenceView lehnt fremde Formate ab", () => {
  assert.equal(evidenceView(null), null);
  assert.equal(evidenceView({ schema: "anders/1" }), null);
  assert.equal(evidenceBlockText({ reason: "tree_dirty", text: "Worktree hat uncommittete Änderungen" }),
    "Worktree hat uncommittete Änderungen");
});

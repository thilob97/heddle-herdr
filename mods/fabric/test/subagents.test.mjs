// Tests der Subagenten-Logik im Fabric-Fenster: dieselbe Datei wie in der
// Seitenleiste, hier für die Ticket-Sessions. Die eigentliche Logik prüft
// mods/fabric-sidebar/test/subagents.test.mjs; dieser Lauf hält die Fassungen
// gleich und prüft die Ticket-Auswahl.
//   node --test mods/fabric/test/*.test.mjs

import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

import {
  hasFabricSessions, parseSubagents, subagentTreeRows, subagentsForTicket,
} from "../subagents.js";

const NOW = 1_800_000_000_000;
const MIN = 60_000;

test("Die Fassung in mods/fabric-sidebar bleibt wortgleich", () => {
  const here = dirname(fileURLToPath(import.meta.url));
  const own = readFileSync(join(here, "..", "subagents.js"), "utf8");
  const peer = readFileSync(join(here, "..", "..", "fabric-sidebar", "subagents.js"), "utf8");
  assert.equal(peer, own);
});

test("Ticket-Sessions: nur Einträge mit Baum und passendem Ticket", () => {
  const entries = parseSubagents(JSON.stringify([
    { ticket: "T-12", agent: "zap", session: "heddle-zap-t-12", subagents: [{ id: "A", name: "A", status: "running" }] },
    { ticket: "T-12", agent: "ada", session: "heddle-ada-t-12", subagents: [] },
    { ticket: "T-3", agent: "zap", session: "heddle-zap-t-3", subagents: [{ id: "B", name: "B", status: "done" }] },
  ]));
  assert.deepEqual(subagentsForTicket(entries, "t-12").map((entry) => entry.session), ["heddle-zap-t-12"]);
  assert.deepEqual(subagentsForTicket(entries, "T-9"), []);
});

test("Baumzeilen für das Ticket: Einrückung und erledigte zusammengefasst", () => {
  const old = NOW - 11 * MIN;
  const rows = subagentTreeRows([
    {
      id: "A", name: "A", status: "running", started_at: NOW - MIN, updated_at: NOW - MIN,
      children: [
        { id: "A/B", name: "B", status: "done", started_at: NOW - 4 * MIN, updated_at: old, ended_at: old },
      ],
    },
  ], { now: NOW });
  assert.deepEqual(rows.map((row) => [row.kind, row.name ?? row.label, row.depth]), [
    ["node", "A", 0],
    ["settled", "1 erledigt", 1],
  ]);
});

test("Abfrage nur bei lebender Fabric-Sitzung", () => {
  assert.equal(hasFabricSessions([{ name: "heddle-zap-t-1", state: "live", labels: {} }]), true);
  assert.equal(hasFabricSessions([{ name: "bash", state: "live", labels: {} }]), false);
  assert.equal(hasFabricSessions([{ name: "heddle-zap-t-1", state: "exited", labels: {} }]), false);
});

#!/bin/sh
# Erzeugt die README-Videos in docs/videos/ aus einer isolierten Herdr-Instanz.
#
#  1. legt ein temporäres Demo-Repo, einen Demo-Roster und 10 Tickets an,
#  2. baut ein temporäres HERDR_APP_HOME (Kopie der Core-Mods plus dieses
#     Checkouts) und hängt einen nur dort aktiven Video-Treiber ein,
#  3. nimmt die Bildschirme per `herdr-app shot` als Stop-Motion auf, während
#     der Treiber dieselben Methoden wie die sichtbaren Knöpfe aufruft,
#  4. kodiert je Ablauf ein animiertes WebP und ein MP4 mit ffmpeg aus Docker.
#
# Das echte Herdr-Fenster, ~/.config/herdr-app und ~/.local/share/heddle
# werden nur gelesen (Core-Mods kopiert), nie verändert. Der Datenordner ist
# ausschließlich $BASE/heddle.
#
# Voraussetzungen: herdr-app, heddle, hc, git, node, sqlite3, docker.
# Aufruf:  sh scripts/videos.sh
# Ergebnis: docs/videos/*.webp und docs/videos/*.mp4

set -eu

ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
REAL_HOME=${REAL_HOME:-$HOME}
LIVE_APP="$REAL_HOME/.config/herdr-app"
BASE=${HEDDLE_VIDEO_ROOT:-/tmp/heddle-herdr-videos}
APP_HOME="$BASE/app"
USER_HOME="$BASE/userhome"
HEDDLE_HOME="$BASE/heddle"
DEMO="$BASE/demo/werkstatt"
OUT="$ROOT_DIR/docs/videos"
SQLITE=/usr/bin/sqlite3
SESSION=hsvid
FFMPEG_IMAGE=${FFMPEG_IMAGE:-jrottenberg/ffmpeg:6-alpine}
CROP="crop=2200:1400:180:112,scale=1200:-2:flags=lanczos"

say() { printf '%s\n' "$*"; }
die() { printf 'videos.sh: %s\n' "$*" >&2; exit 1; }

for tool in herdr-app heddle hc git node docker; do
  command -v "$tool" >/dev/null 2>&1 || die "$tool fehlt im PATH"
done
[ -x "$SQLITE" ] || SQLITE=$(command -v sqlite3 || true)
[ -n "$SQLITE" ] || die "sqlite3 fehlt"
[ -d "$LIVE_APP/mods" ] || die "Core-Mods fehlen: $LIVE_APP/mods"
[ -f "$LIVE_APP/layouts/fabric.json" ] || die "Layout fehlt: $LIVE_APP/layouts/fabric.json"

HEDDLE_BIN=$(command -v heddle)
export HEDDLE_BIN

cleanup() {
  set +e
  if [ -n "${APP_PID:-}" ]; then
    env HOME="$USER_HOME" HERDR_APP_HOME="$APP_HOME" HEDDLE_HOME="$HEDDLE_HOME" \
      HC_SESSION="$SESSION" HEDDLE_TICK_AUTOSTART=0 herdr-app do app.quit >/dev/null 2>&1
    sleep 1
  fi
  env HOME="$USER_HOME" HEDDLE_HOME="$HEDDLE_HOME" HC_SESSION="$SESSION" \
    heddle orchestrator stop werkstatt >/dev/null 2>&1
  env HOME="$USER_HOME" HC_SESSION="$SESSION" hc server stop >/dev/null 2>&1
  if [ "${KEEP:-0}" != "1" ]; then rm -rf "$BASE"; fi
}
trap cleanup EXIT HUP INT TERM

say "Arbeitsordner: $BASE"
rm -rf "$BASE"
mkdir -p "$APP_HOME" "$USER_HOME" "$HEDDLE_HOME" "$DEMO/src" "$DEMO/test" "$DEMO/.fabric" "$OUT"

# ---------- Demo-Repo ----------

cat > "$DEMO/README.md" <<'EOF'
# Werkstatt

Auftragsverwaltung für eine kleine Möbelwerkstatt: Kunden, Bestellungen und
Rechnungen. Die Daten liegen in SQLite; die HTTP-Schicht ist bewusst dünn.

```sh
npm test
npm start
```
EOF
cat > "$DEMO/package.json" <<'EOF'
{
  "name": "werkstatt",
  "version": "0.4.2",
  "private": true,
  "type": "module",
  "scripts": {
    "start": "node src/server.js",
    "test": "node --test"
  }
}
EOF
cat > "$DEMO/src/orders.js" <<'EOF'
// Bestellungen: Positionen, Summen und Steuer.

export const TAX_RATE = 0.19;

function roundCents(value) {
  return Math.round(value * 100) / 100;
}

export function lineTotal(line) {
  return roundCents(line.quantity * line.unitPrice);
}

export function orderNet(order) {
  return roundCents(order.lines.reduce((sum, line) => sum + lineTotal(line), 0));
}

export function orderTax(order) {
  return roundCents(orderNet(order) * TAX_RATE);
}

export function orderGross(order) {
  return roundCents(orderNet(order) + orderTax(order));
}
EOF
cat > "$DEMO/src/customers.js" <<'EOF'
// Kundensuche und Stammdaten.

export function normalizeEmail(value) {
  return String(value ?? "").trim().toLowerCase();
}

export function findCustomer(customers, query) {
  const needle = normalizeEmail(query);
  if (!needle) return null;
  return customers.find((customer) => normalizeEmail(customer.email) === needle) ?? null;
}
EOF
cat > "$DEMO/src/invoices.js" <<'EOF'
// Rechnungen: Nummernkreis und offene Posten.

let nextNumber = 1042;

export function invoiceNumber() {
  nextNumber += 1;
  return `RE-${new Date().getFullYear()}-${nextNumber}`;
}

export function outstanding(invoices, today = new Date()) {
  return invoices
    .filter((invoice) => !invoice.paidAt && new Date(invoice.dueAt) < today)
    .reduce((sum, invoice) => sum + invoice.amount, 0);
}
EOF
cat > "$DEMO/test/orders.test.js" <<'EOF'
import test from "node:test";
import assert from "node:assert/strict";
import { orderNet, orderTax, orderGross } from "../src/orders.js";

const order = {
  lines: [
    { quantity: 2, unitPrice: 129.9 },
    { quantity: 1, unitPrice: 49.5 },
  ],
};

test("Nettosumme rundet jede Position auf Cent", () => {
  assert.equal(orderNet(order), 309.3);
});

test("Steuer und Brutto passen zur Nettosumme", () => {
  assert.equal(orderTax(order), 58.77);
  assert.equal(orderGross(order), 368.07);
});
EOF
cat > "$DEMO/.fabric/verify.sh" <<'EOF'
#!/bin/sh
set -eu
node --test
EOF
chmod +x "$DEMO/.fabric/verify.sh"
git -C "$DEMO" init -q -b main
git -C "$DEMO" -c user.name=Werkstatt -c user.email=werkstatt@localhost add -A
git -C "$DEMO" -c user.name=Werkstatt -c user.email=werkstatt@localhost \
  commit -qm "Grundgerüst: Bestellungen, Kunden und Rechnungen"
BASE_COMMIT=$(git -C "$DEMO" rev-parse HEAD)

# ---------- Roster ----------

cat > "$BASE/roster.json" <<EOF
{
  "max_sessions": 6,
  "reviewer": "ada",
  "orchestrator": { "argv": ["sh", "-c", "sleep 900"], "prompt": "prompts/orchestrator.md" },
  "agents": [
    {"name": "jonas", "role": "umsetzer", "color": "c1", "prompt": "prompts/jonas.md",
     "argv": ["sh", "-c", "sleep 900"]},
    {"name": "ada", "role": "prüferin", "color": "c2", "prompt": "prompts/ada.md",
     "argv": ["sh", "-c", "sleep 900"]},
    {"name": "mira", "role": "recherche", "color": "c3", "prompt": "prompts/mira.md",
     "argv": ["sh", "-c", "sleep 900"]},
    {"name": "noa", "role": "dokumentation", "color": "c4", "prompt": "prompts/noa.md",
     "argv": ["sh", "-c", "sleep 900"]}
  ],
  "blueprints": [
    {"name": "jonas", "role": "umsetzer", "color": "c1", "prompt": "prompts/jonas.md",
     "argv": ["sh", "-c", "sleep 900"]},
    {"name": "ada", "role": "prüferin", "color": "c2", "prompt": "prompts/ada.md",
     "argv": ["sh", "-c", "sleep 900"]},
    {"name": "mira", "role": "recherche", "color": "c3", "prompt": "prompts/mira.md",
     "argv": ["sh", "-c", "sleep 900"]},
    {"name": "noa", "role": "dokumentation", "color": "c4", "prompt": "prompts/noa.md",
     "argv": ["sh", "-c", "sleep 900"]}
  ],
  "teams": [
    {
      "name": "werkstatt",
      "repos": ["$DEMO"],
      "orchestrator": {
        "argv": ["sh", "-c", "sleep 900"],
        "prompt": "prompts/orchestrator-werkstatt.md"
      },
      "members": [
        {"blueprint": "jonas"},
        {"blueprint": "ada"},
        {"blueprint": "mira"},
        {"blueprint": "noa"}
      ],
      "reviewer": "ada",
      "max_sessions": 4,
      "brief": "Auftragsverwaltung für die Werkstatt: Bestellungen, Rechnungen, Versand.",
      "fabric": "standard"
    }
  ],
  "max_sessions_total": 8,
  "fabrics": [ { "name": "standard", "note": "Kundenportal · Werkstatt" } ]
}
EOF

export HOME="$USER_HOME" HEDDLE_HOME HERDR_APP_HOME="$APP_HOME"
export HC_SESSION="$SESSION" HEDDLE_TICK_AUTOSTART=0
heddle list --json >/dev/null
"$SQLITE" "$HEDDLE_HOME/heddle.db" \
  "INSERT OR REPLACE INTO config(key,value,updated_at) VALUES('roster', readfile('$BASE/roster.json'), strftime('%s','now')*1000);"

mkdir -p "$HEDDLE_HOME/prompts"
cat > "$HEDDLE_HOME/prompts/jonas.md" <<'EOF'
# jonas

Rolle: Umsetzer. Lies dein Ticket, setze es im Worktree um, prüfe mit
`heddle verify` und übergib mit `heddle verdict` an ada.
EOF
for n in ada mira noa; do
  printf '# %s\n\nRolle: Teammitglied der Werkstatt.\n' "$n" > "$HEDDLE_HOME/prompts/$n.md"
done
printf 'Verteile neue Tickets an das Team und halte den Überblick.\n' \
  > "$HEDDLE_HOME/prompts/orchestrator-werkstatt.md"
printf 'Verteile neue Tickets.\n' > "$HEDDLE_HOME/prompts/orchestrator.md"

heddle prompt set jonas --text "$(cat "$HEDDLE_HOME/prompts/jonas.md")" --from mensch >/dev/null
heddle prompt set ada --text 'Rolle: Prüferin. Prüfe den Diff und schreibe dein Urteil mit heddle verdict.' --from mensch >/dev/null
heddle prompt set mira --text 'Rolle: Recherche. Sammle Fakten im Ticket und schlage Entscheidungen vor.' --from mensch >/dev/null
heddle prompt set noa --text 'Rolle: Dokumentation. Halte README, Entscheidungen und Lehren aktuell.' --from mensch >/dev/null
heddle prompt set orchestrator --team werkstatt --text 'Verteile neue Tickets an das Team und halte den Überblick.' --from mensch >/dev/null

# ---------- Tickets ----------

heddle new "Bestellübersicht: Summen werden falsch gerundet" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "Bestellbestätigung per E-Mail" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "Kundensuche nach E-Mail-Adresse" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "CSV-Export für die Buchhaltung" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "Rechnungs-PDF mit Werkstatt-Logo" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "Lieferschein auf A5 drucken" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "Dunkles Design im Kundenportal" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "Rabattstaffel: Prozent oder Festbetrag?" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "Alte REST-Schnittstelle entfernen" --repo "$DEMO" --no-wake --from mensch >/dev/null
heddle new "E-Mail-Vorlagen für Rechnungen übersetzen" --repo "$DEMO" --no-wake --from mensch >/dev/null

cat > "$BASE/T-1.md" <<'EOF'
Auf der Bestellübersicht weichen die Summen um einzelne Cent von der
Rechnung ab. Jede Position muss auf Cent gerundet werden, erst danach wird
summiert.

## Abnahmekriterien

- Jede Position wird auf Cent gerundet, bevor sie in die Summe geht.
- Netto, Steuer und Brutto stimmen mit der Rechnung überein.
- Die Tests decken einen Auftrag mit drei Positionen ab.
EOF
cat > "$BASE/T-2.md" <<'EOF'
Nach dem Absenden einer Bestellung bekommt der Kunde sofort eine
Bestätigung: Bestellnummer, Positionen, Summe und frühester Liefertermin.

## Abnahmekriterien

- Die Mail geht innerhalb von zehn Sekunden raus.
- Sie enthält Bestellnummer und die vollständige Positionsliste.
- Ein fehlgeschlagener Versand wird im Verlauf vermerkt.
EOF
cat > "$BASE/T-3.md" <<'EOF'
Im Kundenportal fehlt die Suche nach E-Mail-Adresse. Das Team sucht Kunden
bisher über die Rechnungsnummer und verliert dabei Zeit.

## Abnahmekriterien

- Suche ignoriert Groß-/Kleinschreibung und Leerzeichen am Rand.
- Genau ein Treffer öffnet die Kundenakte, mehrere zeigen eine Liste.
- Kein Treffer zeigt einen leeren Zustand mit Hinweis.
EOF
cat > "$BASE/T-4.md" <<'EOF'
Die Buchhaltung bekommt die Monatsumsätze bisher als PDF und tippt sie ab.
Stattdessen soll ein CSV-Export die Bestellungen des gewählten Monats
liefern: Datum, Bestellnummer, Kunde, Netto, Steuer, Brutto.

## Abnahmekriterien

- Der Export enthält alle Bestellungen des Monats, sortiert nach Datum.
- Beträge stehen mit Punkt als Dezimaltrenner und zwei Nachkommastellen.
- Semikolon trennt die Spalten, damit deutsches Excel direkt öffnet.
- Eine Testdatei prüft Kopfzeile, Sortierung und Beträge.
EOF
cat > "$BASE/T-5.md" <<'EOF'
Die Rechnung ist ein schlichtes PDF. Auf der Werkstatt-Seite fehlt bislang
das Logo, auf der Kundenrechnung steht nur der Text.

## Abnahmekriterien

- Das Logo steht oben rechts, maximal 40 mm breit.
- Die Rechnungsnummer bleibt auch bei langen Kundennamen lesbar.
- Das PDF bleibt unter 200 KB.
EOF
cat > "$BASE/T-6.md" <<'EOF'
Für kleine Werkstätten ist A4 zu groß: Lieferscheine sollen auf A5 passen und
gefalzt in die Versandtasche gehen.

## Abnahmekriterien

- A5 hochkant, zwei Lieferscheine pro A4-Blatt.
- Positionen brechen um, statt abgeschnitten zu werden.
- Die Seitenzahl steht unten rechts.
EOF
cat > "$BASE/T-7.md" <<'EOF'
Im Kundenportal soll es ein dunkles Design geben. Das Haus ist abends bis
21 Uhr offen, und der Bildschirm im Verkaufsraum blendet.

## Abnahmekriterien

- Umschalter in den Einstellungen, Auswahl bleibt erhalten.
- Kontrast mindestens 4,5:1 für Text.
- Bilder und Diagramme bleiben lesbar.
EOF
cat > "$BASE/T-8.md" <<'EOF'
Zwei Kunden fragen nach Staffelrabatten: ab 10 Stück 5 %, ab 25 Stück 10 %.
Offen ist, ob der Rabatt prozentual auf den Nettopreis geht oder als
Festbetrag je Position abgezogen wird.

## Abnahmekriterien

- Die Entscheidung steht in `.fabric/decisions.md`.
- Die Bestellsumme zeigt den Rabatt als eigene Zeile.
- Die Rechnung nennt den Rabattgrund.
EOF
cat > "$BASE/T-9.md" <<'EOF'
Die alte REST-Schnittstelle unter `/api/v1` wird seit dem Umstieg auf die
neuen Endpunkte nicht mehr aufgerufen. Sie kostet Pflege und verwirrt beim
Einstieg.

## Abnahmekriterien

- Keine Aufrufe mehr in den Logs der letzten 30 Tage.
- Die alten Handler und Tests sind entfernt.
- Der Umstieg ist im README vermerkt.
EOF
cat > "$BASE/T-10.md" <<'EOF'
Die Rechnungs-Mail ist nur auf Deutsch. Zwei Kunden im Elsass und in den
Niederlanden bekommen sie in ihrer Sprache.

## Abnahmekriterien

- Vorlagen für Deutsch, Französisch und Niederländisch.
- Die Sprache kommt aus der Kundenakte, Standard ist Deutsch.
- Betreff und Anrede sind übersetzt, Beträge bleiben gleich formatiert.
EOF
for t in T-1 T-2 T-3 T-4 T-5 T-6 T-7 T-8 T-9 T-10; do
  heddle edit "$t" --body-file "$BASE/$t.md" --from mensch >/dev/null
done

heddle close T-1 --commit "$BASE_COMMIT" --note "Rundung je Position, Tests grün." --from mensch >/dev/null
heddle close T-2 --commit "$BASE_COMMIT" --note "Bestätigung geht nach dem Absenden raus." --from mensch >/dev/null
heddle assign T-3 mira --from mensch >/dev/null; heddle status T-3 doing --from mensch >/dev/null
heddle assign T-5 jonas --from mensch >/dev/null; heddle status T-5 todo --from mensch >/dev/null
heddle assign T-6 jonas --from mensch >/dev/null; heddle status T-6 todo --from mensch >/dev/null
heddle assign T-7 noa --from mensch >/dev/null
heddle assign T-8 mira --from mensch >/dev/null; heddle status T-8 doing --from mensch >/dev/null
heddle assign T-9 noa --from mensch >/dev/null
heddle drop T-9 "Wird nicht mehr gebraucht: niemand ruft /api/v1 auf." --from mensch >/dev/null
heddle assign T-10 noa --from mensch >/dev/null

# ---------- Prüf-Ticket mit Diff ----------

heddle assign T-4 jonas --from mensch >/dev/null
heddle dispatch T-4 --from mensch >/dev/null 2>&1 || true
WORKTREE="$USER_HOME/.herdr/worktrees/werkstatt/heddle-T-4-csv-export-fuer-die-buchhaltung"
[ -d "$WORKTREE" ] || die "Worktree fehlt: $WORKTREE"
cat > "$WORKTREE/src/export.js" <<'EOF'
// CSV-Export für die Buchhaltung: eine Zeile je Bestellung.

import { orderNet, orderTax, orderGross } from "./orders.js";

export const COLUMNS = ["Datum", "Bestellnummer", "Kunde", "Netto", "Steuer", "Brutto"];

function money(value) {
  return Number(value).toFixed(2);
}

function cell(value) {
  const text = String(value ?? "");
  return /[";\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

export function csvRow(order) {
  return [
    order.date,
    order.number,
    order.customer,
    money(orderNet(order)),
    money(orderTax(order)),
    money(orderGross(order)),
  ].map(cell).join(";");
}

export function monthCsv(orders, month) {
  const rows = orders
    .filter((order) => String(order.date).startsWith(month))
    .sort((left, right) => String(left.date).localeCompare(String(right.date)))
    .map(csvRow);
  return [COLUMNS.join(";"), ...rows].join("\r\n");
}
EOF
cat > "$WORKTREE/test/export.test.js" <<'EOF'
import test from "node:test";
import assert from "node:assert/strict";
import { monthCsv } from "../src/export.js";

const orders = [
  {
    date: "2026-11-18", number: "B-2051", customer: "Familie Berger",
    lines: [{ quantity: 1, unitPrice: 890 }],
  },
  {
    date: "2026-11-04", number: "B-2048", customer: "Praxis am Markt",
    lines: [{ quantity: 4, unitPrice: 129.9 }],
  },
  {
    date: "2026-10-30", number: "B-2046", customer: "Altbestand",
    lines: [{ quantity: 1, unitPrice: 10 }],
  },
];

test("Export enthält nur den Monat, nach Datum sortiert", () => {
  const lines = monthCsv(orders, "2026-11").split("\r\n");
  assert.equal(lines.length, 3);
  assert.match(lines[1], /^2026-11-04;B-2048/);
  assert.match(lines[2], /^2026-11-18;B-2051/);
});

test("Kopfzeile nennt die sechs Spalten", () => {
  assert.equal(monthCsv([], "2026-11"), "Datum;Bestellnummer;Kunde;Netto;Steuer;Brutto");
});

test("Beträge tragen Punkt und zwei Nachkommastellen", () => {
  const row = monthCsv(orders, "2026-11").split("\r\n")[2];
  assert.match(row, /;890\.00;169\.10;1059\.10$/);
});
EOF
git -C "$WORKTREE" -c user.name=jonas -c user.email=jonas@werkstatt.local add -A
git -C "$WORKTREE" -c user.name=jonas -c user.email=jonas@werkstatt.local \
  commit -qm "feat(export): CSV für Monatsumsätze"
heddle verify T-4 --from jonas >/dev/null 2>&1 || die "Checks für T-4 sind rot"
heddle verdict T-4 pass "Export geprüft: Spalten, Sortierung und Beträge stimmen; Tests grün." --from ada >/dev/null
heddle handover T-4 "CSV-Export steht, Tests grün. Bitte Diff ansehen und abnehmen." --from jonas >/dev/null

# ---------- Verlauf, Frage, Entscheidung ----------

heddle comment T-3 --from jonas --no-wake "Der Index auf lower(email) fehlt noch. @mira kannst du die Trefferzahlen aus dem letzten Monat ziehen?" >/dev/null
heddle comment T-4 --from ada --no-wake "Diff gelesen: Sortierung, Semikolon und Beträge passen. @jonas die Spalte Kunde bleibt bei langen Namen lesbar." >/dev/null
heddle comment T-4 --from mensch --no-wake "Danke, sieht gut aus. Bitte im nächsten Lauf auch den Oktober mit exportieren." >/dev/null
heddle comment T-5 --from jonas --no-wake "Logo liegt als SVG vor; ich skaliere auf 40 mm. @noa stimmt die Bildunterschrift im Handbuch?" >/dev/null
heddle comment T-6 --from jonas --no-wake "Die Kasse druckt direkt A5. Ich prüfe den Rand oben." >/dev/null
heddle comment T-7 --from noa --no-wake "Kontrastwerte sind gemessen; der Umschalter fehlt noch in den Einstellungen." >/dev/null
heddle comment T-10 --from noa --no-wake "Französisch ist gesetzt; Niederländisch prüft @mira gegen die Kundenakte." >/dev/null
heddle comment T-8 --from mira "@mensch Der Rabatt soll prozentual auf den Nettopreis gehen, nicht als Festbetrag je Position. Dann bleibt die Rundung in der Rechnung konsistent." >/dev/null
heddle decide propose T-8 "Rabatt prozentual auf den Nettopreis, nicht als Festbetrag je Position." \
  --from mira --reason "Die Buchhaltung rechnet je Position auf Cent; ein Festbetrag verschiebt die Steuer." >/dev/null

heddle index >/dev/null
heddle orchestrator start werkstatt >/dev/null 2>&1 || true

# ---------- App-Home ----------

cp -R "$LIVE_APP/mods" "$APP_HOME/mods"
cp -R "$LIVE_APP/layouts" "$APP_HOME/layouts"
cp -R "$LIVE_APP/icons" "$APP_HOME/icons"
cp "$LIVE_APP/settings.json" "$LIVE_APP/keys.json" "$APP_HOME/"
if [ -d "$LIVE_APP/frame" ]; then cp -R "$LIVE_APP/frame" "$APP_HOME/frame"; fi
for m in fabric fabric-sidebar fabric-toast agents-filtered; do
  rm -rf "$APP_HOME/mods/$m"
  cp -R "$ROOT_DIR/mods/$m" "$APP_HOME/mods/$m"
done
cp "$ROOT_DIR/scripts/video-driver.js" "$APP_HOME/mods/fabric/video-driver.js"

node - "$APP_HOME/mods/fabric/main.js" <<'NODE'
const fs = require("fs");
const path = process.argv[2];
let text = fs.readFileSync(path, "utf8");
const importLine = 'import { View, div } from "gpui-kit";';
const initEnd = "      });\n    }\n  }\n\n  async close() {";
if (!text.includes('video-driver.js')) {
  if (!text.includes(importLine) || !text.includes(initEnd)) {
    throw new Error("Anker für den Video-Treiber fehlt in main.js");
  }
  text = text.replace(importLine, importLine + '\nimport { startVideoDriver } from "./video-driver.js";');
  text = text.replace(initEnd,
    "      });\n    }\n    if (this.isApp) startVideoDriver(this, cx);\n  }\n\n  async close() {");
  fs.writeFileSync(path, text);
}
NODE

herdr-app check "$APP_HOME/mods/fabric" >/dev/null || die "gepatchter Fabric-Mod lädt nicht"

cat > "$APP_HOME/shared.json" <<EOF
{"layout":"fabric","frame.welcomed":"finished","fabric.route":{"page":"board"},"fabric.selected":"T-4","fabric.previewWindow":true,"fabric.notify":{"enabled":false,"quiet_from":0,"quiet_to":0},"fabric.sidebarCollapsed":[],"fabric.tickAttempt":$(node -e 'process.stdout.write(String(Date.now()+3600000))')}
EOF
printf '{"places":{},"kept":{}}\n' > "$APP_HOME/windows.json"
"$SQLITE" "$HEDDLE_HOME/heddle.db" \
  "INSERT OR REPLACE INTO meta(key,value) VALUES('last_tick', cast(strftime('%s','now')*1000 as text));"
heddle index >/dev/null

# ---------- Start und Aufnahme ----------

nohup env HOME="$USER_HOME" HERDR_APP_HOME="$APP_HOME" HEDDLE_HOME="$HEDDLE_HOME" \
  HC_SESSION="$SESSION" HEDDLE_TICK_AUTOSTART=0 HEDDLE_BIN="$HEDDLE_BIN" \
  herdr-app > "$BASE/app.log" 2>&1 &
APP_PID=$!

i=0
while [ "$i" -lt 40 ]; do
  if env HOME="$USER_HOME" HERDR_APP_HOME="$APP_HOME" HEDDLE_HOME="$HEDDLE_HOME" \
      HC_SESSION="$SESSION" herdr-app status >/dev/null 2>&1; then
    break
  fi
  i=$((i+1)); sleep 0.5
done
[ "$i" -lt 40 ] || die "Herdr wurde nicht bereit; siehe $BASE/app.log"
sleep 3

send() {
  seq=$(node -e 'process.stdout.write(String(Date.now()))')
  printf '%s\t%s\n' "$seq" "$1" > "$APP_HOME/video-command.txt.tmp"
  mv "$APP_HOME/video-command.txt.tmp" "$APP_HOME/video-command.txt"
}

record() {
  name=$1
  dir="$BASE/frames/$name"
  mkdir -p "$dir"
  : > "$dir/.recording"
  (
    n=0
    while [ -f "$dir/.recording" ]; do
      file="$dir/f$(printf '%05d' "$n").png"
      if ! env HOME="$USER_HOME" HERDR_APP_HOME="$APP_HOME" HEDDLE_HOME="$HEDDLE_HOME" \
        HC_SESSION="$SESSION" herdr-app shot "$file" >/dev/null 2>&1; then
        if [ "$n" -gt 0 ]; then
          cp "$dir/f$(printf '%05d' $((n-1))).png" "$file"
        fi
      fi
      n=$((n+1))
      sleep 0.08
    done
    echo "$n" > "$dir/count"
  ) &
  cap=$!
  t0=$(node -e 'process.stdout.write(String(Date.now()))')
  "flow_$2"
  t1=$(node -e 'process.stdout.write(String(Date.now()))')
  rm -f "$dir/.recording"
  wait "$cap"
  count=$(cat "$dir/count")
  fps=$(node -e "process.stdout.write(String(Math.max(3, Math.round(($count*1000)/($t1-$t0)))))")
  printf '%s: %s Bilder, %s fps\n' "$name" "$count" "$fps" > "$dir/meta"
  say "$(cat "$dir/meta")"
  printf '%s\n' "$fps" > "$dir/fps"
}

flow_board() {
  send "route board"; sleep 2.2
  send "route ticket T-4"; sleep 2.8
  send "changes"; sleep 3.8
  send "accept"; sleep 3.6
  send "modal-close"; sleep 0.6
}

flow_new() {
  send "route board"; sleep 2.0
  send "new"; sleep 2.2
  send "new-repo $DEMO"; sleep 0.5
  send "new-title Bestellung stornieren und Erstattung anstoßen"; sleep 2.0
  send "new-create"; sleep 3.2
  send "route board"; sleep 2.5
}

flow_inbox() {
  send "route inbox"; sleep 2.0
  send "inbox-filter question"; sleep 2.2
  send "route ticket T-8"; sleep 2.8
  send "comment-draft Prozentual auf den Nettopreis, damit die Steuer je Position stimmt."; sleep 1.8
  send "comment-send"; sleep 3.2
  send "route inbox"; sleep 2.2
  send "inbox-filter all"; sleep 1.8
}

say "Aufnahme läuft …"
record board-ticket board
record neues-ticket new
record posteingang inbox

# ---------- Kodieren ----------

mkdir -p "$OUT"
docker run --rm "$FFMPEG_IMAGE" -version >/dev/null 2>&1 || die "ffmpeg-Image $FFMPEG_IMAGE fehlt"

encode() {
  name=$1
  dir="$BASE/frames/$name"
  fps=$(cat "$dir/fps")
  docker run --rm -v "$BASE:/work" -v "$ROOT_DIR:/repo" -w /work "$FFMPEG_IMAGE" \
    -y -hide_banner -loglevel error -framerate "$fps" -i "frames/$name/f%05d.png" \
    -vf "$CROP" -an -c:v libx264 -preset slow -crf 26 -pix_fmt yuv420p \
    -movflags +faststart "/repo/docs/videos/$name.mp4"
  docker run --rm -v "$BASE:/work" -v "$ROOT_DIR:/repo" -w /work "$FFMPEG_IMAGE" \
    -y -hide_banner -loglevel error -framerate "$fps" -i "frames/$name/f%05d.png" \
    -vf "fps=6,$CROP" -an -c:v libwebp -lossless 0 -q:v 55 -loop 0 \
    "/repo/docs/videos/$name.webp"
}

for name in board-ticket neues-ticket posteingang; do
  say "Kodiere $name …"
  encode "$name"
  webp=$(wc -c < "$OUT/$name.webp")
  mp4=$(wc -c < "$OUT/$name.mp4")
  printf '  %s.webp %s KB · %s.mp4 %s KB\n' "$name" "$((webp/1024))" "$name" "$((mp4/1024))"
  [ "$webp" -le 3145728 ] || die "$name.webp ist größer als 3 MB"
  [ "$mp4" -le 8388608 ] || die "$name.mp4 ist größer als 8 MB"
done

say "Fertig: $OUT"

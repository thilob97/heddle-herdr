# heddle-herdr – Projekt-Steckbrief

## Zweck
Die Herdr-Mods für heddle: Der Mensch schreibt ein Ticket in einem Satz, der Orchestrator formuliert und verteilt, Agenten arbeiten und sprechen sich ausschließlich im Ticket ab. `@name` weckt den Genannten. Dieses Repo enthält die Oberfläche dafür (Fenster, Seitenleiste, Toast, gefilterte Agentenliste) und die zugehörige Doku. Konzept: `docs/concept.md`.

## Nutzer
Ein Mensch (Thilo) als Auftraggeber und Abnehmer, dazu die Agenten aus dem Roster (SQLite, `heddle roster --json`): Orchestrator, Umsetzer `zap`, Prüferin `ada`.

## Architektur kurz
- CLI `heddle` (Go, Repo `thilob97/heddle`), mindestens v0.5.1. Speicher ist SQLite unter `$HEDDLE_HOME`, Standard `~/.local/share/heddle/heddle.db` (nicht getrackt).
- Die Mods suchen das CLI beim Start (`HEDDLE_BIN`, `~/.local/bin`, Homebrew, `/usr/local/bin`, `/usr/bin`, `PATH`) und fragen den Datenordner mit `heddle config show --json` ab. Einzelheiten: `README.md`.
- Mods (JS, Herdr-Mod-API): `mods/fabric/` (Fenster mit Tickets, Inbox, Timeline, Workflows, Pipelines, Repos, Team), `mods/fabric-sidebar/`, `mods/fabric-toast/`, `mods/agents-filtered/`.
- Ausgeliefert wird über `install.sh` (POSIX) und `install.ps1` (Windows): Kopie aus dem Release-Archiv oder `--link` auf den Checkout. Installationsziel ist `${HERDR_APP_HOME:-~/.config/herdr-app}/mods/<name>`.
- Layouts (`layouts/fabric.json`) und Tasten (`keys.json`) bleiben in der Herdr-Konfiguration `thilob97/herdr-config`; dieses Repo hängt nur die Mods ein.
- Vertrag für Daten, CLI, Wecken und Mod: `docs/fabric.md`; UI: `docs/fabric-ui.md`.

## Wichtige Befehle
```sh
.fabric/verify.sh                          # gesamter Nachweis (Schritte aus .fabric/pipeline.json)
node --test mods/fabric/test/*.test.mjs    # Mod-Tests
herdr-app check mods/fabric                # Mod prüfen
./install.sh --link                        # Checkout in Herdr verlinken (Hot Reload)
heddle preview start|shot|stop ID          # UI-Nachweis je Worktree
```

## Konventionen
- Sprache in Code-Kommentaren, Ausgaben und Doku: Deutsch.
- Logik-Änderungen (`mods/*/*.js` außer `views/`) brauchen einen geänderten Test; `heddle handover` erzwingt das.
- CLI-Änderungen gehören ins heddle-Repo.
- UI-Kriterien werden per Screenshot über `heddle preview shot` belegt.
- Tests hängen nicht an der Wanduhr (`HEDDLE_NOW`).
- Dateien unter `.fabric/` committet `heddle` selbst.
- Die Mods bleiben ohne zusätzliche Laufzeit-Abhängigkeiten; nur Node-Standardbibliothek in Tests.

## Tabus
- Arbeit für Agenten läuft nur über `heddle`-Tickets, nicht über Chat oder interne Subagenten.
- Kein Merge und kein Push durch Agenten. `heddle accept` gehört dem Menschen.
- Keine zusätzlichen Laufzeit-Abhängigkeiten in den Mods.
- `data/`, `telemetry/` und Laufzeitdateien werden nicht committet.

## Links
- Repo: https://github.com/thilob97/heddle-herdr
- CLI: https://github.com/thilob97/heddle
- Lehren: `.fabric/lessons.md` · Entscheidungen: `.fabric/decisions.md`
- Recherche: `docs/factory-research.md` · QA-Läufe: `docs/qa/`

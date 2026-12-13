# heddle-herdr

<p align="center"><img src="docs/assets/heddle-logo.svg" width="360" alt="heddle: türkiser Pixel-Planet mit Bernstein-Monden"></p>

Die Herdr-Mods für [heddle](https://github.com/thilob97/heddle): Tickets, Board,
Posteingang, Team und Automatisierung als Fenster, dazu Seitenleiste, Toast und
eine gefilterte Agentenliste.

![Fabric-Board](docs/assets/fabric-board-scope.png)

| Mod | Was er zeigt |
|---|---|
| `fabric` | Das Fabric-Fenster: Posteingang, Board, Tickets, Statistik, Fabrics/Teams/Repos, Workflows, Pipelines, Prompts, Vorlagen, Einstellungen. Dazu die Panels `tickets` und `timeline`. |
| `fabric-sidebar` | Fabrics und Agenten in der Seitenleiste, inklusive Posteingang-Zähler, Orchestrator-Start und der internen Subagenten-Bäume unter ihrer Sitzung. |
| `fabric-toast` | Benachrichtigungen aus Fabric mit „Öffnen“-Knopf. |
| `agents-filtered` | Die normale Agentenliste ohne die Karten, die bereits die Fabric-Seitenleiste zeigt. |

## Screenshots

**Board** – Entwurf bis Fertig; T-4 wartet in der Prüfung.

![Fabric-Board mit fünf Stufen](docs/screenshots/board.png)

**Ticket** – T-4 mit Abnahmekriterien, Checks, Urteil und Verlauf.

![Ticket-Detail mit Verlauf](docs/screenshots/ticket-verlauf.png)

**Seitenleiste** – Fabric, laufender Orchestrator und Agent.

![Fabric-Seitenleiste mit Orchestrator](docs/screenshots/sidebar.png)

**Posteingang** – offene Entscheidung, Prüfung und Frage an den Menschen.

![Posteingang mit Entscheidung, Prüfung und Frage](docs/screenshots/inbox.png)

### Videos

Drei Abläufe aus derselben Demo, als animiertes WebP inline und als MP4
verlinkt. Erzeugt mit `scripts/videos.sh` aus einer isolierten Instanz.

**Board → Ticket → Änderungen → Abnehmen** · [MP4](docs/videos/board-ticket.mp4)

![Board, Ticket, Diff und Abnehmen-Dialog](docs/videos/board-ticket.webp)

**Neues Ticket anlegen** · [MP4](docs/videos/neues-ticket.mp4)

![Neues Ticket anlegen und im Board sehen](docs/videos/neues-ticket.webp)

**Posteingang → Frage beantworten** · [MP4](docs/videos/posteingang.mp4)

![Frage im Posteingang beantworten](docs/videos/posteingang.webp)

Die Mods schreiben nie selbst. Jede Änderung läuft über die CLI `heddle`; gelesen
wird die SQLite-Datenbank (`heddle.db`) ausschließlich mit
`/usr/bin/sqlite3 -json` und `PRAGMA query_only=ON`.

## Voraussetzungen

- **Herdr** (macOS, Linux oder Windows) mit dem Mod-Ordner
  `~/.config/herdr-app/mods` beziehungsweise `$HERDR_APP_HOME`.
- **heddle ≥ v0.5.1**, installiert nach
  [heddle/README](https://github.com/thilob97/heddle#installation).
  Der Installer legt es unter `~/.local/bin/heddle` ab; Homebrew, `/usr/local/bin`
  und `/usr/bin` werden genauso gefunden.
- Ein Layout, das die Mods einhängt (z. B. `layouts/fabric.json`), und ein Team in
  heddle, dem die Repos zugeordnet sind.

## Installation

```sh
curl -fsSL https://raw.githubusercontent.com/thilob97/heddle-herdr/main/install.sh | sh
```

Das lädt das neueste Release-Archiv, prüft die SHA-256-Summe und kopiert die vier
Mods nach `${HERDR_APP_HOME:-~/.config/herdr-app}/mods/<name>` sowie das
Fabric-Layout nach `${HERDR_APP_HOME:-~/.config/herdr-app}/layouts/fabric.json`.
Danach prüft der Installer jeden Mod mit `herdr-app check`, sofern die App
installiert ist. Eine vorhandene Datei, die nicht von diesem Installer stammt,
ersetzt er nur mit `--force`.

Bestimmtes Release, lokales Archiv oder Checkout:

```sh
curl -fsSL https://raw.githubusercontent.com/thilob97/heddle-herdr/main/install.sh |
  sh -s -- --version v1.0.0

git clone https://github.com/thilob97/heddle-herdr.git
cd heddle-herdr
./install.sh --from-dir .
```

### Aktualisieren

Den Installer erneut ausführen. Bereits installierte Mods und Layouts werden
ersetzt; der Mod-Ordner wird von Herdr live neu geladen.

```sh
cd heddle-herdr && git pull && ./install.sh --from-dir .
```

### Entfernen

```sh
cd heddle-herdr && ./install.sh --uninstall
```

Der Installer merkt sich in `$HERDR_APP_HOME/heddle-herdr-install.txt`, welche Mods
und Layouts er angelegt hat, und entfernt nur diese.

### Windows

```powershell
irm https://raw.githubusercontent.com/thilob97/heddle-herdr/main/install.ps1 -OutFile install.ps1
powershell -ExecutionPolicy Bypass -File install.ps1
```

Optionen wie `-Link`, `-FromDir`, `-Version v1.0.0`, `-Uninstall` und `-Force`
entsprechen dem Shell-Installer. `-Link` legt für Mods Junctions an, braucht also
keine Administratorrechte; das Layout wird als Symlink verlinkt, ersatzweise als
Hardlink auf dasselbe Laufwerk.

## Entwicklung

```sh
git clone https://github.com/thilob97/heddle-herdr.git ~/Developer/heddle-herdr
cd ~/Developer/heddle-herdr
./install.sh --link
```

`--link` setzt für jeden Mod einen Symlink und für das Layout einen Symlink auf
den Checkout. Herdr lädt `mods/<name>/` live nach: eine gespeicherte Datei
erscheint ohne Neustart. Nach dem ersten Anlegen neuer Mod-Namen hilft ein
Neustart der App.

Prüfen:

```sh
node --test mods/fabric/test/*.test.mjs
node --test mods/fabric-sidebar/test/*.test.mjs
node --test mods/agents-filtered/test/*.test.mjs
herdr-app check mods/fabric
herdr-app check mods/fabric-sidebar
herdr-app check mods/fabric-toast
herdr-app check mods/agents-filtered
```

`herdr-app check` lädt den Mod einmal und ist die einzige Prüfung, die die
Herdr-API wirklich ausführt; sie läuft lokal, nicht in CI.

### Aufbau

```
mods/fabric/            Fenster, Leser, Ansichten, Tests
mods/fabric-sidebar/    Seitenleiste, Leser, Tests
mods/fabric-toast/      Toast-Variante
mods/agents-filtered/   gefilterte Agentenliste
layouts/fabric.json     Fabric-Layout (Seitenleiste, Board, Agenten)
docs/                   Konzept, Vertrag, UI-Spezifikation, QA
.fabric/                Projekt-/Prüfdateien für heddle-Teams
install.sh              Installer (POSIX)
install.ps1             Installer (Windows)
```

## Wie die Mods heddle finden

Beim Start sucht jeder Mod das CLI in dieser Reihenfolge und nimmt den ersten
Treffer, der `heddle config show --json` beantwortet:

1. `HEDDLE_BIN` (eigener Pfad, aus der echten Umgebung gelesen)
2. `~/.local/bin/heddle` (Installer; Windows: `%LOCALAPPDATA%\Programs\heddle\heddle.exe`)
3. `/opt/homebrew/bin/heddle` (Homebrew auf Apple Silicon)
4. `/usr/local/bin/heddle` (Homebrew auf Intel, manuelle Installation)
5. `/usr/bin/heddle`
6. `heddle` aus `PATH`

Den Datenordner fragt der Mod beim CLI ab (`heddle config show --json`). Damit
gelten `HEDDLE_HOME` und `~/.config/heddle/config.toml` beziehungsweise
`%APPDATA%\heddle\config.toml` unverändert; ohne Angabe ist es
`~/.local/share/heddle` (Windows: `%LOCALAPPDATA%\heddle`). Die Datenbank liegt
dann unter `<Datenordner>/heddle.db`.

Findet sich kein CLI, bleiben die Installer-Pfade als Vorgabe stehen, und die
Oberfläche zeigt den Fehler des Aufrufs statt still leer zu bleiben.

## Dokumentation

- [Konzept](docs/concept.md) – warum Ticket, Kanal und Protokoll dasselbe sind
- [Vertrag](docs/fabric.md) – Daten, CLI, Wecken, Mod
- [UI-Spezifikation](docs/fabric-ui.md) – Flächen, Begriffe, Verhalten
- [Fabrik-Research](docs/factory-research.md) – übernommene Muster
- [QA-Läufe](docs/qa/) – Prüfberichte mit Screenshots

## Lizenz

MIT, siehe [LICENSE](LICENSE).

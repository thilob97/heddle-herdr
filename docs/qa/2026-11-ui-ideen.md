# UI/UX-Ideenliste Fabric: Belegte, priorisierte Verbesserungen und neue Bedienabläufe

**Ticket:** T-147 · **Datum:** 2026-11-28 · **Basis:** `main`
**Rolle:** `xen` (UI / UX Designer)
**Umfang:** `mods/fabric/main.js`, `mods/fabric/model.js`, `mods/fabric/ui.js`, `mods/fabric/views/*.js`, `mods/fabric-sidebar/main.js`, `mods/fabric-sidebar/model.js`, `mods/fabric-toast/main.js`, `docs/fabric-ui.md`.
**Abgrenzung:** Die 44 Befunde `U-01` bis `U-44` aus der Bestandsaufnahme `docs/qa/2026-11-ui-audit.md` (T-115, umgesetzt in T-116, T-117, T-121, T-123, T-124, T-129, T-131) sind erledigt und werden hier nicht wiederholt. Anders als in T-115 umfasst diese Liste neben Aufräumarbeiten auch Verbesserungen der Bedienabläufe und neue UI-Funktionen.

---

## 1. Ergebnis und Überblick

Die Untersuchung umfasst **17 aktuelle Vorschau-Screenshots** (alle mit `heddle preview shot T-147` in einer isolierten Vorschau-Instanz unter `/tmp/heddle-preview/T-147` aufgenommen, am Ticket T-147 angehängt und unter `docs/assets/ui-ideen/` abgelegt) sowie **26 belegte, priorisierte UI-Ideen (`I-01` bis `I-26`)**.

### Verteilung nach Art, Nutzen und Aufwand

| Art | Anzahl | Ideen-IDs |
|---|---:|---|
| **Aufräumen** | 10 | `I-01`, `I-03`, `I-04`, `I-05`, `I-06`, `I-08`, `I-10`, `I-14`, `I-18`, `I-19` |
| **Bedienablauf** | 11 | `I-02`, `I-07`, `I-09`, `I-11`, `I-13`, `I-15`, `I-16`, `I-17`, `I-20`, `I-23`, `I-26` |
| **neue Funktion** | 5 | `I-12`, `I-21`, `I-22`, `I-24`, `I-25` |
| **Gesamt** | **26** | **`I-01` bis `I-26`** |

| Nutzen \ Aufwand | **S** (klein) | **M** (mittel) | **L** (groß) | Summe |
|---|---:|---:|---:|---:|
| **hoch** | 11 (`I-01`, `I-03`, `I-05`, `I-06`, `I-08`, `I-10`, `I-13`, `I-16`, `I-19`, `I-20`, `I-22`) | 3 (`I-11`, `I-12`, `I-17`) | 0 | **14** |
| **mittel** | 9 (`I-02`, `I-04`, `I-07`, `I-14`, `I-15`, `I-18`, `I-23`, `I-25`, `I-26`) | 3 (`I-09`, `I-21`, `I-24`) | 0 | **12** |
| **niedrig** | 0 | 0 | 0 | **0** |
| **Summe** | **20** | **6** | **0** | **26** |

---

## 2. Begutachtung der sechs neuen Ansichten seit 2026-11-25

Alle sechs seit der Bestandsaufnahme T-115 direkt auf `main` hinzugekommenen Ansichten (sowie der neue Pause-Schalter und die Bestandsseiten) wurden in der Vorschau-Instanz begutachtet und mit aktuellen Screenshots unter `docs/assets/ui-ideen/` belegt:

| Neue Ansicht / Funktion (Commits) | Aktuelle Screenshots (`docs/assets/ui-ideen/` · Ticket-Anhang T-147) | Behandelte Ideen | Wichtigste Befunde in Kürze |
|---|---|---|---|
| **1. Seite Fabrics & globaler Fabric-Filter**<br>(`mods/fabric/views/fabrics.js`, `mods/fabric/main.js`, `073d176`, `f7cb653`) | ![fabrics-render-fehler](../assets/ui-ideen/fabrics-render-fehler.png)<br>`docs/assets/ui-ideen/fabrics-render-fehler.png` (Anhang `1-20261128-123258-594-98923.png`)<br>![fabrics-uebersicht](../assets/ui-ideen/fabrics-uebersicht.png)<br>`docs/assets/ui-ideen/fabrics-uebersicht.png` (Anhang `2-20261128-123359-316-98923.png`)<br>![repos-fabric-filter](../assets/ui-ideen/repos-fabric-filter.png)<br>`docs/assets/ui-ideen/repos-fabric-filter.png` (Anhang `12-20261128-124022-482-98923.png`) | `I-01`, `I-02`, `I-03`, `I-04` | **Fataler Render-Absturz** beim ersten Öffnen (`detail()` ruft `app.ensureFabricForm()` während `render` auf, `InputState.new` wirft, `I-01`); Team-Karten übergeben beim Klick kein Ziel-Team und Repo-Zeilen sind nicht klickbar (`I-02`); Posteingang-Badges und Repo-Kopfzähler ignorieren `app.fabricScope`, und die linke Navigation hat keinen Scrollcontainer bei mehreren Fabrics (`I-03`); doppelte Kopfleisten im Bereich `Fabrics` (`I-04`). |
| **2. Seite Statistik**<br>(`mods/fabric/views/stats.js`, `e3f242f`, `8e17173`) | ![statistik-voll](../assets/ui-ideen/statistik-voll.png)<br>`docs/assets/ui-ideen/statistik-voll.png` (Anhang `4-20261128-123521-689-98923.png`)<br>![statistik-pruefungen-laeufe](../assets/ui-ideen/statistik-pruefungen-laeufe.png)<br>`docs/assets/ui-ideen/statistik-pruefungen-laeufe.png` (Anhang `6-20261128-123633-746-98923.png`)<br>![statistik-ladezustand](../assets/ui-ideen/statistik-ladezustand.png)<br>`docs/assets/ui-ideen/statistik-ladezustand.png` (Anhang `3-20261128-123433-953-98923.png`) | `I-05`, `I-06`, `I-07` | Englische Rohschlüssel `pass`/`fail` und verwechselbarer Begriff `verworfen` (mit abgeschnittenem Untertext `Urteil ungültig: main be...`) in Karte „Prüfungen“ plus Rohzahlen abseits `ui.SPACE`/`ui.RADIUS` (`I-05`); der heutige Tag (rechteste Säule) erhält in 14/30/90-Tage-Ansicht nie ein X-Achsen-Datum, Tage mit `0` haben keine Grundlinie (`I-06`); redundante `Sicht`-Reiter bei nur einem Team und fehlender Drilldown auf KPI-Kacheln (`I-07`). |
| **3. Seite Befehle**<br>(`mods/fabric/views/commands.js`, `8e2780d`) | ![befehle-voll](../assets/ui-ideen/befehle-voll.png)<br>`docs/assets/ui-ideen/befehle-voll.png` (Anhang `7-20261128-123713-772-98923.png`)<br>![befehle-folgenreich](../assets/ui-ideen/befehle-folgenreich.png)<br>`docs/assets/ui-ideen/befehle-folgenreich.png` (Anhang `8-20261128-123751-900-98923.png`) | `I-08`, `I-09`, `I-17` | Top-Level-Befehle nach einer Mehrwort-Gruppe (z. B. `dispatch` nach `heddle preview -> start, shot, stop`) haben denselben Einzug und keinen Gruppenkopf und wirken wie Unterbefehle der Vorgängergruppe (`I-08`); veraltete Ticket-Vorbelegung bei Ticketwechsel, Freitext statt Dropdown ab 9 `choices`, fehlender `Abbrechen`-Knopf bei `Wirklich ausführen` und fehlendes Kopieren/Zurücksetzen (`I-09`). |
| **4. Seite Posteingang**<br>(`mods/fabric/views/inbox.js`, `d555ac5`, `0ad509c`, `a2be1e3`) | ![posteingang-voll](../assets/ui-ideen/posteingang-voll.png)<br>`docs/assets/ui-ideen/posteingang-voll.png` (Anhang `9-20261128-123828-778-98923.png`)<br>![posteingang-pruefung](../assets/ui-ideen/posteingang-pruefung.png)<br>`docs/assets/ui-ideen/posteingang-pruefung.png` (Anhang `10-20261128-123909-722-98923.png`) | `I-03`, `I-10`, `I-11`, `I-12` | Doppelter Posteingang-Knopf im selben Fenster (links in der Navigation und oben rechts in der Kopfleiste, beide gleichzeitig aktiv, `I-10`); Inline-`Abnehmen` mergt sofort ohne Bestätigungsdialog, ohne Diff-Ansicht, ohne Nachweis-Bilder, ohne `Nur PR öffnen` und ohne `Abbrechen` bei `Zurückweisen senden` (`I-11`); `model.oneLine` zerstört Markdown-Listen in Fragen vor dem Rendering, und Fragen fehlt eine direkte Inline-Antwort (`I-12`). |
| **5. Seitenleiste mit Fabric-Gruppen**<br>(`mods/fabric-sidebar/main.js`, `model.js`, `158eb9d`, `8b0ac59`, `1d5f12d`) | ![seitenleiste-fabrics](../assets/ui-ideen/seitenleiste-fabrics.png)<br>`docs/assets/ui-ideen/seitenleiste-fabrics.png` (Anhang `19-20261128-130006-306-44064.png`) | `I-13`, `I-14` | Kein Knopf zum Öffnen des Fabric-Fensters im Seitenleisten-Kopf (`Fabric`), aufgeklappte Fabrics ohne laufende Terminals verbergen ihre Teams hinter `"Keine aktiven Sitzungen"`, und der Filter-Knopf zwingt das Fenster auch beim Aufheben des Filters auf `Board` (`I-13`); eingeklappte Fabrics blenden die farbigen Aktiv-/Ticket-Pillen aus, `index.paused` wird in der Seitenleiste ignoriert, plus Rohwerte abseits der Token (`I-14`). |
| **6. Repo-Hinzufügen-Dialog & Pause-Schalter**<br>(`mods/fabric/views/repos.js`, `dialogs.js`, `settings.js`, `7fdd25d`, `8c1c8da`) | ![dialog-repo-hinzufuegen](../assets/ui-ideen/dialog-repo-hinzufuegen.png)<br>`docs/assets/ui-ideen/dialog-repo-hinzufuegen.png` (Anhang `11-20261128-123945-976-98923.png`)<br>![einstellungen-pause](../assets/ui-ideen/einstellungen-pause.png)<br>`docs/assets/ui-ideen/einstellungen-pause.png` (Anhang `15-20261128-124309-483-98923.png`) | `I-15`, `I-16` | Repo-Hinzufügen-Dialog bietet keine Schnellauswahl bereits bekannter Repos/Space-Ordner, lässt `Ort` unter `Neues Repo` leer und streckt den `ui.tabs`-Hintergrund auf volle `532 px` Dialogbreite (`I-15`); `Fabric pausieren` beendet laufende Sessions sofort ohne Bestätigungsdialog und fehlt im Autopilot-Popover, und die drei oberen Einstellungskarten brechen bei Standardbreite asymmetrisch (2 + 1) um (`I-16`). |
| **Übrige Seiten (Board, Tickets, Ticket-Detail, Workflows, Pipelines, Team, Zeitverlauf, Toasts)** | ![board-voll](../assets/ui-ideen/board-voll.png)<br>`docs/assets/ui-ideen/board-voll.png` (Anhang `18-20261128-124512-765-98923.png`)<br>![ticket-detail-voll](../assets/ui-ideen/ticket-detail-voll.png)<br>`docs/assets/ui-ideen/ticket-detail-voll.png` (Anhang `13-20261128-124105-903-98923.png`)<br>![workflows-voll](../assets/ui-ideen/workflows-voll.png)<br>`docs/assets/ui-ideen/workflows-voll.png` (Anhang `16-20261128-124353-992-98923.png`)<br>![workflows-kein-lauf](../assets/ui-ideen/workflows-kein-lauf.png)<br>`docs/assets/ui-ideen/workflows-kein-lauf.png` (Anhang `17-20261128-124437-326-98923.png`) | `I-17` bis `I-26` | Kopfleisten-Suche auf 12 von 14 Ansichten ohne Wirkung (`I-17`); doppelte Navigations-Icons (`terminal` und `prompt` je doppelt, `I-18`); im Sidepanel `Tickets` (`panel: true`) verschluckter Untertitel, fehlende Suche & Fabric-Filter sowie totes `ui.stageRow` (`I-19`); `Zurück`/`Esc` im Ticket-Detail ignoriert Herkunftsseite, `Zu entscheiden` verdrängt Beschreibung/Verlauf, `Basis` verliert Änderungen ohne `Enter` (`I-20`); Diff ohne Zeilennummern/Hunk-Farbe (`I-21`); `Workflows` ohne `Neu`-Knopf im Leerzustand und ohne `Starten`-Knopf für Läufe (`I-22`); `stockt seit …`-Chip in Info-Blau statt Warnfarbe + fehlender `Wartet auf mich`-/Status-Filter (`I-23`); Wissensdateien nicht im UI öffenbar (`I-24`); Pipelines-/Zeitverlauf-Filter (`I-25`); Sammel-Toast ohne Sprung in den Posteingang (`I-26`). |

---

## 3. Übersichtsmatrix aller 26 Ideen (`I-01` bis `I-26`)

| ID | Seite / Ansicht | Ort (`Datei:Zeile`) | Art | Nutzen | Aufwand | Kurzbeschreibung |
|---|---|---|---|---|---|---|
| **I-01** | Fabrics | `mods/fabric/views/fabrics.js:256`, `mods/fabric/main.js:1514-1525, 2009-2012` | Aufräumen | hoch | S | Render-Absturz (`InputState.new(...) cannot run during render`) beim ersten Öffnen der Seite `Fabrics` beheben. |
| **I-02** | Fabrics | `mods/fabric/views/fabrics.js:41, 125, 138-149, 183, 224-240, 271-286` | Bedienablauf | mittel | S | Team-Karten zielgenau zum Team und Repo-Zeilen zum Repo verlinken; Notiz im Detail-Kopf zeigen und sechsfache `standard`-Redundanz sowie unmöglichen Löschen-Knopf bei `standard` abbauen. |
| **I-03** | Globaler Fabric-Filter, Rahmen, Posteingang, Repos | `mods/fabric/main.js:1477, 2044-2078, 5014-5059, 5510, 5516`, `mods/fabric/views/repos.js:63, 77, 311` | Aufräumen | hoch | S | Posteingang-Badges, Repo-Kopfzähler und Repo-Erstauswahl an `app.fabricScope` binden; linke Navigationsspalte bei mehreren Fabrics scrollbar machen. |
| **I-04** | Bereich Fabrics (`Übersicht`, `Teams`, `Repos`) | `mods/fabric/main.js:5154-5166`, `mods/fabric/views/fabrics.js:303`, `team.js:619`, `repos.js:310` | Aufräumen | mittel | S | Bereichs-Reiter `Übersicht \| Teams \| Repos` direkt in den Seitenkopf integrieren statt zwei Kopfleisten (`84 px`) übereinander zu stapeln. |
| **I-05** | Statistik | `mods/fabric/views/stats.js:18, 27, 31-32, 44-45, 52, 66, 70, 87-88, 180-190` | Aufräumen | hoch | S | Englische Rohwörter `pass`/`fail` und mehrdeutiges `verworfen` (abgeschnittenes `Urteil ungültig: main be...`) durch `bestanden`, `abgelehnt`, `veraltet` ersetzen; Abstände/Radien auf `ui.SPACE`/`ui.RADIUS` ziehen. |
| **I-06** | Statistik | `mods/fabric/views/stats.js:38-75`, `mods/fabric/model.js:3707-3723` | Aufräumen | hoch | S | X-Achsen-Beschriftung in 14/30/90-Tage-Diagrammen am heutigen Tag (rechts) verankern, 1-px-Grundlinie für 0-Werte zeichnen und gestapelte Säulen auf `CHART_H` normieren. |
| **I-07** | Statistik | `mods/fabric/views/stats.js:180-238, 260-303, 330-337` | Bedienablauf | mittel | S | Redundante `Sicht`-Reiterleiste bei nur einem Team ausblenden und KPI-Kacheln (`Fertig`, `Prüfläufe rot/grün`) als klickbare Sprünge nach `Tickets` bzw. `Pipelines` ausführen. |
| **I-08** | Befehle | `mods/fabric/views/commands.js:14-56` | Aufräumen | hoch | S | Unterbefehle unter `heddle <gruppe>` einrücken und Top-Level-Befehle sauber abgrenzen (damit `dispatch` nicht wie ein Unterbefehl von `heddle preview` aussieht); `×`-Knopf und `ui.emptyState` in der Befehlssuche ergänzen. |
| **I-09** | Befehle | `mods/fabric/views/commands.js:58-166`, `mods/fabric/main.js:1189-1255` | Bedienablauf | mittel | M | Ticket-ID-Vorbelegung bei Auswahlwechsel aktualisieren, `ui.dropdown` für Auswahllisten > 4 Werte nutzen, `Abbrechen` neben `Wirklich ausführen` sowie `Zurücksetzen`- und `Kopieren`-Knöpfe ergänzen. |
| **I-10** | Posteingang, Fenster-Kopfleiste | `mods/fabric/main.js:36, 5040-5047, 5145, 5489-5512` | Aufräumen | hoch | S | Doppelten `Posteingang`-Navigationsknopf in der oberen Kopfleiste im breiten Fenster entfernen (steht bereits samt Badge an Position 1 der linken Navigation). |
| **I-11** | Posteingang | `mods/fabric/views/inbox.js:13-57`, `mods/fabric/main.js:1295-1341` | Bedienablauf | hoch | M | Inline-`Abnehmen` im Posteingang über den Bestätigungsdialog `acceptDialog` (inkl. `Nur PR öffnen`) schützen, `Abbrechen` beim Zurückweisen sowie Diff- und Nachweis-Vorschau in `reviewPanel` ergänzen. |
| **I-12** | Posteingang | `mods/fabric/views/inbox.js:59-141` | neue Funktion | hoch | M | Zeilenumbrüche und Markdown-Listen in Posteingangs-Zeilen erhalten (kein `model.oneLine` vor `TextView.markdown`) und für Fragen (`kind: "question"`) eine direkte Inline-Antwort (`Antworten…`) anbieten. |
| **I-13** | Seitenleiste mit Fabric-Gruppen | `mods/fabric-sidebar/main.js:123-137, 199-214, 223-253, 677-733`, `mods/fabric-sidebar/model.js:251-254, 617-634` | Bedienablauf | hoch | S | Knopf `Im Fenster öffnen` im Seitenleisten-Kopf ergänzen, in aufgeklappten Fabrics ohne aktive Terminals die zugehörigen Teams (`Orchestrator · gestoppt`) zeigen und beim Aufheben des Fabric-Filters nicht zwangsweise aufs `Board` springen. |
| **I-14** | Seitenleiste mit Fabric-Gruppen | `mods/fabric-sidebar/main.js:40-49, 144, 166, 191-204, 234, 247, 672-775` | Aufräumen | mittel | S | Aktiv- und Ticket-Pillen auch an eingeklappten Fabrics zeigen, `index.paused` als `pausiert`-Badge im Seitenleisten-Kopf darstellen und Rohwerte durch Token ersetzen. |
| **I-15** | Repo-Hinzufügen-Dialog | `mods/fabric/views/dialogs.js:645-770`, `mods/fabric/main.js:4111-4167` | Bedienablauf | mittel | S | Bekannte Repos/Space-Ordner im Dialog als Schnellauswahl anbieten, `Ort` bei `Neues Repo` sinnvoll vorbelegen + fokussieren und überbreite `ui.tabs`-Leiste im Dialog linksbündig fassen. |
| **I-16** | Einstellungen (Pause-Schalter), Autopilot | `mods/fabric/views/settings.js:158-203`, `mods/fabric/main.js:1287-1292, 5361-5447` | Bedienablauf | hoch | S | Beim Einschalten von `Fabric pausieren` laufende Sessions im Bestätigungsdialog nennen, Pause-Status im Autopilot-Popover zeigen und die drei oberen Einstellungskarten auf `min_w(260)` für eine bündige Dreierreihe bringen. |
| **I-17** | Kopfleiste (Globale Suche) | `mods/fabric/main.js:310-315, 1693-1697, 1733-1741, 5101-5121` | Bedienablauf | hoch | M | Kopfleisten-Suche (`/`) kontextsensitiv an die aktive Seite (`Posteingang`, `Befehle`, `Pipelines`, `Workflows`, `Repos`) binden bzw. außerhalb von Ticketlisten bei `Enter` zur gefilterten `Tickets`-Ansicht springen. |
| **I-18** | Fenster-Navigation | `mods/fabric/main.js:35-47, 5040-5082` | Aufräumen | mittel | S | Doppelte Navigations-Icons (`terminal` für Pipelines & Befehle, `prompt` für Prompts & Vorlagen) durch unterscheidbare Icons ersetzen und die 11 Punkte in drei Gruppen gliedern. |
| **I-19** | Sidepanel Tickets (`views/tickets-page.js`) | `mods/fabric/views/tickets-page.js:47-122`, `mods/fabric/ui.js:173, 665-742, 1185-1198` | Aufräumen | hoch | S | Im Sidepanel `Tickets` (`panel: true`) den durch `compact: true` verschluckten Untertitel (`offen · in Prüfung`) sowie Suche und Fabric-Filter gemäß `docs/fabric-ui.md:14` sichtbar machen und toten Baustein `ui.stageRow` entfernen. |
| **I-20** | Ticket-Detail | `mods/fabric/views/ticket.js:58-71, 444-471, 880`, `mods/fabric/main.js:155-158, 867-869, 1395-1422, 1689, 1743-1795` | Bedienablauf | hoch | S | `Zurück`/`Esc` im Ticket-Detail zur tatsächlichen Herkunftsseite (`Board`, `Posteingang`, `Statistik`, `Pipelines`) führen, bereits entschiedene Karten einklappbar machen und `Basis`-Feld in `dirtySections`/`⌘S` sichern. |
| **I-21** | Ticket-Detail (Änderungen & Diff) | `mods/fabric/views/ticket.js:218-290, 338-393` | neue Funktion | mittel | M | Diff-Ansicht mit Zeilennummern, Hunk-Header- und `+`/`-`-Zeilenhintergrund, scrollbarer Dateiliste ab 8 Dateien und `Vorherige/Nächste Datei`-Navigation ausstatten. |
| **I-22** | Workflows | `mods/fabric/views/workflows.js:163, 188-272, 1059-1082, 1098`, `mods/fabric/main.js:3095-3111` | neue Funktion | hoch | S | Im Leerzustand `"Keine Workflows"` einen `Neuer Workflow`-Knopf anbieten (statt den Builder unerreichbar zu machen), einen `Starten`-Knopf (`heddle flow run`) im UI ergänzen und `1 Workflows` im Header korrigieren. |
| **I-23** | Board & Tickets-Tabelle | `mods/fabric/views/board.js:60-87, 156-177`, `mods/fabric/views/tickets-page.js:26, 47-88`, `mods/fabric/ui.js:665-742`, `mods/fabric/model.js:2464-2466` | Bedienablauf | mittel | S | `stockt seit …`-Chip in Warnfarbe `t.working` statt Info-Blau `t.accent` zeigen, Ein-Klick-Filter `Wartet auf mich` in `ui.filterBar` sowie das vorhandene `model.stageOptions()` in der `Tickets`-Tabelle einbinden. |
| **I-24** | Repos (Prüfskript & Wissen) | `mods/fabric/views/repos.js:106-144, 195-264` | neue Funktion | mittel | M | Dateien im Wissensordner (`Wissen`) per Klick im UI lesbar/öffenbar machen (Markdown-Vorschau / Bild-Lightbox) und die Aktionsknöpfe `Jetzt testen`/`Speichern`/`Verwerfen` als geschlossene Gruppe umbrechen. |
| **I-25** | Pipelines & Sidepanel Zeitverlauf | `mods/fabric/views/pipelines.js:70-119, 164-209`, `mods/fabric/views/timeline.js:11-39, 101-106` | neue Funktion | mittel | S | In `Pipelines` Schnellfilter (`Alle \| Rot \| Grün`) und `Log kopieren` ergänzen; im `Zeitverlauf` den Knopf `Im Fenster öffnen` bei gewähltem Ticket zum Ticket statt aufs Board führen und Legende als Filter nutzen. |
| **I-26** | Toasts & Team-Formular | `mods/fabric-toast/main.js:21-34, 62-69`, `mods/fabric/main.js:1281-1283`, `mods/fabric/views/team.js:80-115, 562-577` | Bedienablauf | mittel | S | Sammel-Toast (`"N weitere im Posteingang"`) beim Klick auf die Seite `Posteingang` öffnen lassen; auf der Seite `Team` Blaupausen-Zeilen klickbar machen und `Verwerfen` für ungespeicherte Teamkarten ergänzen. |

---

## 4. Detaillierte Ideen (`I-01` bis `I-26`)

### 4.1 Bereich Fabrics und globaler Fabric-Filter (`I-01` bis `I-04`)

#### I-01 · Render-Absturz (`InputState.new(...) cannot run during render`) beim ersten Öffnen der Seite „Fabrics“ beheben
- **Betroffene Seite / Ansicht:** Fabrics (`Übersicht`)
- **Ort (`Datei:Zeile`):** `mods/fabric/views/fabrics.js:256, 297-316`, `mods/fabric/main.js:1418-1419, 1514-1525, 1985-2017`
- **Art:** Aufräumen · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![fabrics-render-fehler](../assets/ui-ideen/fabrics-render-fehler.png) (`docs/assets/ui-ideen/fabrics-render-fehler.png`, Ticket-Anhang `1-20261128-123258-594-98923.png`), `mods/fabric/views/fabrics.js:256`, `mods/fabric/main.js:1514-1525, 2009-2012`.
  - Navigiert der Nutzer zum ersten Mal in einer Sitzung auf die Seite `Fabrics` (`this.navigate("fabrics", {}, cx)` in `main.js:1395-1422`), ist `this.fabricList` noch `null`, sodass `stale` in `ensurePage` (`main.js:1515`) `true` ist. `ensurePage` startet daraufhin in `main.js:1517-1522` einen asynchronen Task (`await this.loadFabrics(cx)`) und kehrt sofort zurück, **ohne** vorab `this.ensureFabricForm(...)` aufzurufen.
  - Direkt danach löst `navigate` in `main.js:1419` (`this.notifyNow()`) den Render-Durchlauf aus. In `renderFabricsPage` (`views/fabrics.js:297-299`) liefert `app.fabricRows()` (`main.js:1962-1971`) über den Fallback `model.fabricRows(this.roster ?? this.index ?? {}, this.tickets)` bereits die vorhandenen Fabrics (mindestens `standard`), sodass `row` nicht `null` ist und `detail(app, cx, t, row)` aufgerufen wird.
  - In `views/fabrics.js:256` ruft `detail()` mitten während `render` `app.ensureFabricForm(row.name)` auf. Weil `this.fabricFormFor` noch `null` ist, führt `ensureFabricForm` in `main.js:2009` und `2012` `InputState.new(...)` aus. GPUI verbietet die Erzeugung von `InputState` innerhalb von `render` und bricht die gesamte Ansicht mit dem Fehler `This view could not be rendered: InputState.new(...) cannot run during render; create state in init() or in an event handler and keep it on the view` ab.
- **Konkreter Vorschlag:**
  - Den Aufruf `app.ensureFabricForm(row.name)` aus `detail()` in `mods/fabric/views/fabrics.js:256` entfernen (`render` darf laut `docs/fabric-ui.md:156` nur lesen).
  - Stattdessen `this.ensureFabricForm(this.fabricSelectedName())` in `mods/fabric/main.js:1515` (synchron zu Beginn des `route.page === "fabrics"`-Zweigs in `ensurePage`, noch vor `if (stale || !this.roster)`), nach jedem `loadRoster` (`main.js:1937`), nach `loadFabrics` (`main.js:2128`) sowie in `selectFabric` (`main.js:2021`) aufrufen.

#### I-02 · Seite „Fabrics“: Team- und Repo-Verweise zielgenau verknüpfen und sechsfache `standard`-Redundanz abbauen
- **Betroffene Seite / Ansicht:** Fabrics (`Übersicht`)
- **Ort (`Datei:Zeile`):** `mods/fabric/views/fabrics.js:41, 125, 138-149, 183, 224-240, 271-286`
- **Art:** Bedienablauf · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![fabrics-uebersicht](../assets/ui-ideen/fabrics-uebersicht.png) (`docs/assets/ui-ideen/fabrics-uebersicht.png`, Ticket-Anhang `2-20261128-123359-316-98923.png`), `mods/fabric/views/fabrics.js:41, 125, 138-149, 183, 224-240, 271-286`.
  - **Sprung auf Team-Karte verliert Kontext (`views/fabrics.js:125`):** `teamCard` ruft beim Klick `app.navigate("team", {}, cx)` ohne Team-Namen auf. Steht der globale Filter `app.fabricScope` auf einer anderen Fabric als der gerade in `Fabrics` betrachteten Fabric (`selected`), zeigt die Seite `Teams` (`views/team.js:582`: `model.scopeTeams(app.roster?.teams, app.fabricScope)`) das eben angeklickte Team überhaupt nicht an.
  - **Repo-Zeilen nicht klickbar (`views/fabrics.js:224-240`):** In `reposSection` werden die Repos einer Fabric als statische Zeilen ohne `cursor_pointer` und ohne `onClick` gerendert, obwohl der Reiter `Repos` eine Ebene daneben liegt.
  - **Widersprüchlicher Notiz-Hinweis und Redundanz (`views/fabrics.js:138-149, 183, 271-286`):** Der Feldhinweis unter `Notiz` (`fabrics.js:148`) verspricht: `"Erscheint in der Fabric-Liste und im Kopf dieser Seite."` — im `detailHeader` (`fabrics.js:286`) wird als `subtitle` jedoch `fabricMeta(row)` statt `row.note` übergeben, sodass die Notiz im Kopf gar nicht erscheint. Gleichzeitig steht bei `standard` sechsmal `standard`/`Standard` im oberen Drittel (`40-41`, `139`, `142-143`, `270-271`), der Chip `1 Team` steht doppelt im Detail-Kopf (`272`) und über der Teamliste (`183`), und rechts oben sitzt für `standard` ein dauerhaft deaktivierter roter Gefahr-Knopf `Fabric löschen` (`273-285`), obwohl `standard` niemals gelöscht werden kann.
- **Konkreter Vorschlag:**
  - Beim Klick auf eine `teamCard` (`views/fabrics.js:125`) `if (app.fabricScope && app.fabricScope !== row.name) app.setFabricScope(row.name, cx); app.navigate("team", { team: team.name }, cx)` aufrufen; in `reposSection` (`views/fabrics.js:228-237`) jede Repo-Zeile mit `.cursor_pointer().hover(...).on_click((_e, cx) => app.selectRepo(path, cx))` zum Repo im Reiter `Repos` verlinken.
  - Im `detailHeader` (`views/fabrics.js:270-286`) den doppelten Chip `count(..., "Team", "Teams")` (`272`) und bei `row.default` den unmöglichen Gefahr-Knopf `Fabric löschen` (`273-285`) weglassen; in `editForm` (`140-143`) bei `row.default` die doppelte `standard · Standard`-Zeile entfernen (der Hinweis in `sectionTitle` Zeile `139` sagt bereits alles).

#### I-03 · Globaler Fabric-Filter: Abweichende Zähler in Posteingang und Repos angleichen und Navigation scrollbar machen
- **Betroffene Seite / Ansicht:** Globaler Fabric-Filter, Rahmen, Posteingang, Repos
- **Ort (`Datei:Zeile`):** `mods/fabric/main.js:1477, 2044-2078, 5014-5059, 5510, 5516`, `mods/fabric/views/repos.js:63, 77, 311`
- **Art:** Aufräumen · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![repos-fabric-filter](../assets/ui-ideen/repos-fabric-filter.png) (`docs/assets/ui-ideen/repos-fabric-filter.png`, Ticket-Anhang `12-20261128-124022-482-98923.png`), ![dialog-repo-hinzufuegen](../assets/ui-ideen/dialog-repo-hinzufuegen.png) (`docs/assets/ui-ideen/dialog-repo-hinzufuegen.png`, Ticket-Anhang `11-20261128-123945-976-98923.png`), `mods/fabric/main.js:1477, 2044-2078, 5014-5059, 5510, 5516`, `mods/fabric/views/repos.js:63, 77, 311`.
  - **Abweichende Posteingang-Zähler (`main.js:5510, 5516` vs. `views/inbox.js:145, 212`):** Ist ein Fabric-Filter aktiv (im Screenshot `Fabric privat`), zeigt die Seite `Posteingang` gefiltert `0 Einträge`, während die Badges in der linken Navigation (`navBadge`, `main.js:5516`) und im Kopfleisten-Knopf (`inboxButton`, `main.js:5510`) ungefiltert `this.inbox.length` (`4`) anzeigen.
  - **Abweichender Repo-Zähler und falsche Repo-Vorauswahl (`views/repos.js:63, 77, 311`, `main.js:1477`):** Auf der Seite `Repos` zeigt die linke Liste unter `gefiltert: Fabric privat` korrekt `1 Repo` (`demo-privat`, `views/repos.js:63, 77`), der Seitenkopf rechts oben (`views/repos.js:311`) zählt jedoch ungefiltert `5 Repos` (`(app.repos ?? []).length`), und `ensurePage` (`main.js:1477`) wählt beim Öffnen ohne `route.path` ungefiltert `(this.repos ?? [])[0]` (`herdr-app` aus Fabric `standard`!) für die rechte Detailspalte aus.
  - **Fehlender Scrollcontainer in der linken Navigation (`main.js:5014-5059`):** Sobald mehr als eine Fabric existiert, rendert `fabricNavRows` (`main.js:2044-2078`, übrigens mit Rohzahlen `.px(10)`, `.h(26)`, `.size(6).rounded(3)`) vor den 11 Hauptseiten eine zusätzliche Fabric-Liste in `nav`. Da `nav` (`main.js:5014`) kein `.overflow_y_scrollbar()` besitzt, füllt die Leiste schon bei 3 Fabrics 98 % der Fensterhöhe (`repos-fabric-filter.png`) und schneidet ab 4 Fabrics oder niedrigerer Fensterhöhe die unteren Navigationspunkte (`Befehle`, `Einstellungen`, `Orchestrator`) ab.
- **Konkreter Vorschlag:**
  - In `navBadge` (`main.js:5515-5518`) und `inboxButton` (`main.js:5510`) die gefilterte Anzahl `model.fabricScopeByTicket(this.inbox, this.tickets, this.fabricScope).length` verwenden.
  - In `views/repos.js:311` und `main.js:1476-1478` die nach `model.scopeRepos(this.repos ?? [], this.roster?.teams ?? [], this.fabricScope)` gefilterte Liste nutzen (und bei Wechsel von `fabricScope` in `setFabricScope`, `main.js:2027-2041`, auf das erste Repo der gewählten Fabric wechseln, falls `this.repoDetail?.path` nicht zur neuen Fabric gehört).
  - Den mittleren Bereich der linken Navigationsspalte (`fabricNavRows` + `NAV` in `main.js:5039-5047`) in einen `v_flex().flex_1().min_h(0).w_full().overflow_y_scrollbar().gap(ui.SPACE.xs)`-Container legen, damit Logo oben und Orchestrator-Pill unten fest stehen und die Navigation dazwischen bei vielen Fabrics sauber scrollt.

#### I-04 · Bereich „Fabrics“: Bereichs-Reiter (`Übersicht | Teams | Repos`) in den Seitenkopf integrieren statt doppelter Kopfleisten
- **Betroffene Seite / Ansicht:** Bereich Fabrics (`Übersicht`, `Teams`, `Repos`)
- **Ort (`Datei:Zeile`):** `mods/fabric/main.js:5154-5166`, `mods/fabric/views/fabrics.js:303-305`, `mods/fabric/views/team.js:619-628`, `mods/fabric/views/repos.js:310-319`
- **Art:** Aufräumen · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![fabrics-uebersicht](../assets/ui-ideen/fabrics-uebersicht.png) (`docs/assets/ui-ideen/fabrics-uebersicht.png`, Ticket-Anhang `2-20261128-123359-316-98923.png`), ![repos-fabric-filter](../assets/ui-ideen/repos-fabric-filter.png) (`docs/assets/ui-ideen/repos-fabric-filter.png`, Ticket-Anhang `12-20261128-124022-482-98923.png`), `mods/fabric/main.js:5154-5166`.
  - Auf den drei Seiten des Bereichs `Fabrics` setzt `main.js:5154-5166` eine eigene Reiterzeile (`#fabric-area-tabs` mit `Übersicht | Teams | Repos` und `gefiltert: Fabric …`) über den Seiteninhalt, und direkt darunter rendert jede der drei Seiten noch einmal ihren vollen `46 px` hohen `ui.header` (und auf `Fabrics` und `Repos` direkt darunter in der linken Spalte zum dritten Mal eine Zähler-Kopfzeile `3 Fabrics` bzw. `1 Repo`). Auf der Seite `Team` steht der Filterhinweis bei aktivem `fabricScope` sogar doppelt untereinander: oben `gefiltert: Fabric privat` (`main.js:5164`) und 24 px darunter im Header `… in privat` (`views/team.js:623`).
- **Konkreter Vorschlag:**
  - Die Reiter `ui.tabs(t, { id: "fabric-area-tabs", items: model.FABRIC_TABS, ... })` direkt in den `ui.header` der Seiten `Fabrics`, `Team` und `Repos` integrieren (genauso wie die Zeitraum-Reiter im `ui.header` von `views/stats.js:317-322` sitzen) und die separate Leiste in `main.js:5154-5166` entfernen. Das spart `38 px` feste Kopfhöhe auf allen drei Seiten und beseitigt die doppelte Filteranzeige.
---

### 4.2 Seite Statistik (`I-05` bis `I-07`)

#### I-05 · Seite „Statistik“: Englische Rohwörter `pass`/`fail` und verwechselbares, abgeschnittenes `verworfen` in „Prüfungen“ korrigieren
- **Betroffene Seite / Ansicht:** Statistik
- **Ort (`Datei:Zeile`):** `mods/fabric/views/stats.js:18, 27, 31-32, 44-45, 52, 66, 70, 87-88, 180-190`
- **Art:** Aufräumen · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![statistik-pruefungen-laeufe](../assets/ui-ideen/statistik-pruefungen-laeufe.png) (`docs/assets/ui-ideen/statistik-pruefungen-laeufe.png`, Ticket-Anhang `6-20261128-123633-746-98923.png`), `mods/fabric/views/stats.js:18-88, 180-190`.
  - **Englische Rohbegriffe (`views/stats.js:181-182`):** In `reviewCard` tragen die ersten beiden Kacheln die rohen englischen Schlüssel `label: "pass"` und `label: "fail"`, obwohl `model.VERDICT_WORDS` (`mods/fabric/model.js:98`) dafür verbindlich `bestanden` und `abgelehnt` definiert und `pipelineCard` direkt darunter (`stats.js:213-214`) deutsch `grün` und `rot` nutzt.
  - **Begriffskollision und abgeschnittener Untertext bei `verworfen` (`views/stats.js:27, 185-189`):** Die vierte Kachel (`reviews.stale_verdicts`) trägt die Überschrift `verworfen` und den Untertext `"Urteil ungültig: main bewegt"`, der durch `.truncate()` in `tile` (`stats.js:27`) bereits bei Standardfensterbreite auf `"Urteil ungültig: main be..."` abgeschnitten wird (`statistik-pruefungen-laeufe.png`). Da `verworfen` im gesamten Produkt und in der `Durchsatz`-Karte direkt darüber (`stats.js:109, 118`) verworfene Tickets (`heddle drop`) bezeichnet, wird ein veraltetes Prüfungsurteil mit verworfenen Tickets verwechselt.
  - **Token-Abweichungen (`views/stats.js:18, 31-32, 44-45, 52, 66, 70, 87-88`):** `stats.js` verwendet rohe Zahlen (`.gap(1)`, `.gap(2)`, `.gap(4)`, `.rounded(2)`, `.rounded(4)`) statt `ui.SPACE` und `ui.RADIUS`.
- **Konkreter Vorschlag:**
  - In `views/stats.js:181-189` die Kachel-Labels auf `model.VERDICT_WORDS.pass` (`"bestanden"`), `model.VERDICT_WORDS.fail` (`"abgelehnt"`) und `"veraltet"` mit dem kürzeren, nicht abschneidenden Untertext `"main hat sich bewegt"` ändern.
  - Die Rohwerte für Abstände und Radien in `views/stats.js` auf `ui.SPACE` (`S.xs`) und `ui.RADIUS` (`ui.RADIUS.s`) umstellen.

#### I-06 · Seite „Statistik“: Fehlende Datumsbeschriftung für den heutigen Tag und unsichtbare 0-Werte in Tagessäulen beheben
- **Betroffene Seite / Ansicht:** Statistik
- **Ort (`Datei:Zeile`):** `mods/fabric/views/stats.js:38-75`, `mods/fabric/model.js:3707-3723`
- **Art:** Aufräumen · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![statistik-voll](../assets/ui-ideen/statistik-voll.png) (`docs/assets/ui-ideen/statistik-voll.png`, Ticket-Anhang `4-20261128-123521-689-98923.png`), ![statistik-pruefungen-laeufe](../assets/ui-ideen/statistik-pruefungen-laeufe.png) (`docs/assets/ui-ideen/statistik-pruefungen-laeufe.png`, Ticket-Anhang `6-20261128-123633-746-98923.png`), `mods/fabric/views/stats.js:38-75`, `mods/fabric/model.js:3707-3723`.
  - **Heutiger Tag (rechts) hat in 14, 30 und 90 Tagen nie ein Datum (`stats.js:73`, `model.js:3721-3723`):** `dayChart` gibt ein Datum unter einer Tagessäule nur aus, wenn `index % step === 0` gilt. Für `14 Tage` (Standard beim Öffnen, `main.js:230`) ist `step = 2` und der letzte Index `13` (`13 % 2 = 1`); für `30 Tage` ist `step = 3` und der letzte Index `29` (`29 % 3 = 2`); für `90 Tage` ist `step = 9` und der letzte Index `89` (`89 % 9 = 8`). Damit bekommt die rechteste Säule (**heute**, im Screenshot `28.11.`, der Tag mit der einzigen Aktivität!) in allen drei Mehrwochen-Ansichten **nie** eine Datumsbeschriftung (die Achse endet bei `27.11.`).
  - **Leere Tage ohne Grundlinie (`stats.js:46-69`):** An Tagen mit Wert `0` rendert `dayChart` eine komplett leere Spalte ohne Grundlinie oder Tick, sodass vor dem heutigen Tag eine 750 px breite leere Fläche ohne visuelle Führung entsteht (`statistik-voll.png`).
  - **Überlauf bei gestapelten Säulen (`stats.js:57-60`, `model.js:3707-3711`):** Bei gestapelten Säulen (`grouped = false`) berechnet `dayChart` die Pixelhöhe jedes Agenten-Segments einzeln mit `model.reportBar(part.value, max, CHART_H)`, das jeden Wert `> 0` auf mindestens `2 px` aufrundet. Bei mehreren Agenten mit kleinen Beträgen am Spitzentag übersteigt die Summe der Segmenthöhen `CHART_H (110 px)`.
- **Konkreter Vorschlag:**
  - Die X-Achsen-Bedingung in `views/stats.js:73` am letzten Tag (heute) verankern: `(days.length - 1 - index) % step === 0`, sodass die rechteste Säule in jedem Zeitraum (7, 14, 30, 90 Tage) garantiert ihr Datum trägt.
  - Am unteren Rand jeder Tagesspalte (`stats.js:46-69`) bei Wert `0` einen `1 px` hohen Sockel in `t.border` zeichnen, damit jeder Tag als Spalte erkennbar und per Hover leicht treffbar ist.
  - Bei gestapelten Säulen die Gesamthöhe der Tagessäule aus der Tagessumme über `model.reportBar(dayTotal, max, CHART_H)` bestimmen und die Segmente anteilig darin aufteilen.

#### I-07 · Seite „Statistik“: Redundante `Sicht`-Reiter bei Einzel-Team ausblenden und KPI-Kacheln klickbar machen
- **Betroffene Seite / Ansicht:** Statistik
- **Ort (`Datei:Zeile`):** `mods/fabric/views/stats.js:13-28, 180-238, 260-303, 330-337`
- **Art:** Bedienablauf · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![statistik-voll](../assets/ui-ideen/statistik-voll.png) (`docs/assets/ui-ideen/statistik-voll.png`, Ticket-Anhang `4-20261128-123521-689-98923.png`), ![statistik-pruefungen-laeufe](../assets/ui-ideen/statistik-pruefungen-laeufe.png) (`docs/assets/ui-ideen/statistik-pruefungen-laeufe.png`, Ticket-Anhang `6-20261128-123633-746-98923.png`), `mods/fabric/views/stats.js:13-28, 180-238, 260-303, 330-337`.
  - **Redundante `Sicht`-Leiste bei nur einem Team (`stats.js:292` vs. `330`):** Während `teamsCard` sich bei weniger als zwei Teams ausblendet (`if (rows.length < 2) return null;` in `stats.js:292`), wird die Reiterleiste `Sicht: Fabric | <team>` (`stats.js:330`) schon ab `teams.length > 0` gerendert. Hat die Fabric (oder der aktive Fabric-Filter) nur ein einziges Team, zeigen beide Reiter exakt dieselben Zahlen. Zudem zeigt `Sicht` alle Roster-Teams (`elricdev`), während `teamsCard` (`report.teams`) Teams ohne Aktivität weglässt (`statistik-voll.png`).
  - **Keine Drilldown-Navigation auf KPI-Kacheln (`stats.js:13-28, 180-190, 212-217, 270-286`):** Sieht der Mensch in der Statistik `2 rot` bei Prüfläufen oder `5 Fertig`, kann er die Kachel nicht anklicken, um zu `Pipelines` oder `Tickets` zu springen.
- **Konkreter Vorschlag:**
  - In `views/stats.js:330` `.when(teams.length > 1 || Boolean(app.reportTeam), ...)` prüfen, damit die `Sicht`-Leiste nur erscheint, wenn es tatsächlich mindestens zwei Teams zu unterscheiden gibt.
  - `tile(t, { ..., onClick, tooltip })` in `views/stats.js:13-28` um optionales `onClick` mit `cursor_pointer()` und `.hover((s) => s.bg(t.hover).border_color(t.input))` erweitern: Klick auf `Fertig` öffnet `Tickets`, Klick auf die Kacheln in `Prüfläufe` (`grün`, `rot`, `abgebrochen`) öffnet `Pipelines`.

---

### 4.3 Seite Befehle (`I-08` bis `I-09`)

#### I-08 · Seite „Befehle“: Hierarchie zwischen Top-Level-Befehlen und `heddle <gruppe>`-Unterbefehlen in der Liste klären
- **Betroffene Seite / Ansicht:** Befehle
- **Ort (`Datei:Zeile`):** `mods/fabric/views/commands.js:14-56`
- **Art:** Aufräumen · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![befehle-voll](../assets/ui-ideen/befehle-voll.png) (`docs/assets/ui-ideen/befehle-voll.png`, Ticket-Anhang `7-20261128-123713-772-98923.png`), `mods/fabric/views/commands.js:14-56`.
  - In `listPane` (`views/commands.js:49-54`) wird eine Gruppenüberschrift `heddle ${group.name}` nur dann ausgegeben, wenn `group.entries.some((entry) => entry.path.length > 1)` gilt (`commands.js:51`). Gleichzeitig haben die Zeilen der Unterbefehle (`commandRow` in `commands.js:17-33`, z. B. `start`, `shot`, `stop` unter `heddle preview`) exakt denselben linken Abstand (`.px(S.s)`) wie Top-Level-Befehle (`entry.path.length === 1`).
  - Dadurch steht im Screenshot `befehle-voll.png` unter der Überschrift `heddle preview` zuerst `start`, `shot`, `stop` und direkt darunter auf exakt derselben Fluchtlinie ohne neue Überschrift der Top-Level-Befehl `dispatch` (`heddle dispatch`), sodass `dispatch` (und ebenso weitere Einzelbefehle nach Mehrwort-Gruppen) visuell wie ein Unterbefehl von `heddle preview` wirkt.
  - Zudem fehlt dem Suchfeld `Befehl suchen…` (`commands.js:44`) ein `×`-Knopf zum Leeren der Suche, und bei 0 Treffern (`commands.js:47-48`) wird nur eine nackte Textzeile `"Kein Befehl passt."` statt `ui.emptyState(..., { compact: true })` gerendert.
- **Konkreter Vorschlag:**
  - In `commandRow` (`views/commands.js:20, 30`) bei Unterbefehlen (`entry.path.length > 1`) die Zeile links um `S.l` einrücken (oder mit einer vertikalen Baumlinie wie in `fabric-sidebar` versehen) und bei Top-Level-Befehlen (`entry.path.length === 1`) das volle Kommando `heddle ${entry.path[0]}` bzw. eine abgrenzende Gruppenüberschrift anzeigen.
  - Im Suchfeld (`commands.js:44`) analog zu `views/pipelines.js:184-191` einen `×`-Icon-Knopf zum Leeren bei nicht-leerem Suchtext und bei `!groups.length` einen kompakten `ui.emptyState` einbauen.

#### I-09 · Seite „Befehle“: Aktuelle Ticket-Vorbelegung, Dropdowns für Auswahllisten und Abbrechen/Kopieren/Zurücksetzen im Formular
- **Betroffene Seite / Ansicht:** Befehle
- **Ort (`Datei:Zeile`):** `mods/fabric/views/commands.js:58-166`, `mods/fabric/main.js:1189-1255`, `mods/fabric/model.js:3650-3693`
- **Art:** Bedienablauf · **Nutzen:** mittel · **Aufwand:** M
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![befehle-voll](../assets/ui-ideen/befehle-voll.png) (`docs/assets/ui-ideen/befehle-voll.png`, Ticket-Anhang `7-20261128-123713-772-98923.png`), ![befehle-folgenreich](../assets/ui-ideen/befehle-folgenreich.png) (`docs/assets/ui-ideen/befehle-folgenreich.png`, Ticket-Anhang `8-20261128-123751-900-98923.png`), `mods/fabric/views/commands.js:58-166`, `mods/fabric/main.js:1189-1255`.
  - **Veraltete Ticket-Vorbelegung (`main.js:1193-1207`):** `selectCommand` erzeugt `this.commandInputs[key]` nur beim ersten Öffnen eines Befehls und legt dort `this.selectedId()` als Default ab. Wählt der Nutzer später ein anderes Ticket aus und kehrt zu `Befehle` zurück, steht in allen bereits einmal angeklickten Befehlen weiterhin die alte Ticket-ID.
  - **Freitext statt Auswahl bei > 8 `choices` (`commands.js:68-80`):** Hat ein Argument mehr als 8 Auswahlwerte (z. B. `heddle preview start --page` mit 9 Werten), fällt `if (arg.choices && arg.choices.length <= 8)` auf ein nacktes `ui.input` zurück, ohne die erlaubten Werte im Formular anzubieten. Bei 5–8 Werten erzeugt `ui.tabs` eine breite, nicht umbrechende Reiterleiste.
  - **Zwei-Klick-Bestätigung ohne `Abbrechen` und ohne Kopieren/Zurücksetzen (`commands.js:101-165`):** Klickt man bei einem `danger`-Befehl (z. B. `heddle accept` in `befehle-folgenreich.png`) auf `Ausführen`, wechselt der Knopf auf `Wirklich ausführen` (`commands.js:144`), ohne dass daneben ein `Abbrechen`-Knopf erscheint. Außerdem fehlt am Befehlszeilen-Vorschaukasten (`160-163`) und am `outputPanel` (`101-122`, das ohne eigene `max_h` die gesamte Formularspalte nach oben wegschiebt) ein `Kopieren`-Knopf sowie ein Knopf zum Zurücksetzen des Formulars.
- **Konkreter Vorschlag:**
  - In `selectCommand` (`main.js:1189-1209`) das `id`-Feld aktualisieren, sofern es noch dem früheren Default entspricht, und im `detailHeader` (`commands.js:140-154`) einen Knopf `Zurücksetzen` sowie im Zustand `confirming` (`this.commandConfirm === key`) einen Knopf `Abbrechen` (`this.commandConfirm = null`) anzeigen.
  - In `argControl` (`commands.js:68-80`) `ui.tabs` nur bis `choices.length <= 4` verwenden und für `choices.length > 4` ein `ui.dropdown` rendern.
  - An der Befehlszeilen-Vorschau (`commands.js:160-163`) und am `outputPanel` (`commands.js:113-122`, begrenzt auf `max_h(280).overflow_y_scrollbar()`) je einen `Kopieren`-Icon-Knopf (`app.copyText`) ergänzen.

---

### 4.4 Seite Posteingang (`I-10` bis `I-12`)

#### I-10 · Fenster-Rahmen & Posteingang: Doppelten Posteingang-Knopf in der Kopfleiste im breiten Fenster entfernen
- **Betroffene Seite / Ansicht:** Posteingang, Fenster-Kopfleiste
- **Ort (`Datei:Zeile`):** `mods/fabric/main.js:36, 5040-5047, 5145, 5489-5512`
- **Art:** Aufräumen · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![posteingang-voll](../assets/ui-ideen/posteingang-voll.png) (`docs/assets/ui-ideen/posteingang-voll.png`, Ticket-Anhang `9-20261128-123828-778-98923.png`), `mods/fabric/main.js:36, 5040-5047, 5145, 5489-5512`.
  - Solange der Posteingang früher ein Popover in der Kopfleiste war, brauchte er einen Trigger-Knopf oben rechts. Seit den Commits `d555ac5` / `0ad509c` ist `Posteingang` jedoch die erste reguläre Seite der linken Hauptnavigation (`NAV[0]` in `main.js:36`, `#fabric-nav-inbox` mit Zähler-Badge). Trotzdem wurde in der oberen Kopfleiste (`main.js:5145, 5489-5512`) zusätzlich der große Knopf `#fabric-inbox-button` (`Posteingang 4`) beibehalten, der exakt dasselbe tut (`this.navigate("inbox", {}, cx)`). Auf der Seite `Posteingang` leuchten dadurch zwei `Posteingang 4`-Knöpfe gleichzeitig im selben Fenster (`posteingang-voll.png`).
- **Konkreter Vorschlag:**
  - Den Kopfleisten-Knopf `this.inboxButton(t, cx, this.compact)` in `mods/fabric/main.js:5145` entfernen (wie bei der Autopilot-Lampe in T-116 `U-18`, die von zwei Orten auf genau einen Ort im Fenster reduziert wurde). In sowohl der breiten Navigation (`main.js:5040-5047`) als auch der kompakten Icon-Navigation (`main.js:5074-5082`) steht `Posteingang` samt Zähler-Badge bereits prominent an erster Position.

#### I-11 · Seite „Posteingang“: Inline-Abnahme durch Bestätigungsdialog, PR-Option, Diff-/Nachweis-Vorschau und Abbrechen beim Zurückweisen vervollständigen
- **Betroffene Seite / Ansicht:** Posteingang
- **Ort (`Datei:Zeile`):** `mods/fabric/views/inbox.js:13-57`, `mods/fabric/main.js:1295-1341`
- **Art:** Bedienablauf · **Nutzen:** hoch · **Aufwand:** M
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![posteingang-pruefung](../assets/ui-ideen/posteingang-pruefung.png) (`docs/assets/ui-ideen/posteingang-pruefung.png`, Ticket-Anhang `10-20261128-123909-722-98923.png`), ![posteingang-voll](../assets/ui-ideen/posteingang-voll.png) (`docs/assets/ui-ideen/posteingang-voll.png`, Ticket-Anhang `9-20261128-123828-778-98923.png`), `mods/fabric/views/inbox.js:13-57`, `mods/fabric/main.js:1295-1341`.
  - **Unbestätigter Sofort-Merge (`views/inbox.js:47-56`, `main.js:1318-1324`):** Ein Klick auf `Abnehmen` in `reviewPanel` ruft `app.acceptFromInbox(id)` auf und führt **sofort ohne Bestätigungsdialog** `heddle accept` (Merge in `main`, Löschen von Branch und Worktree, Beenden laufender Sessions!) aus. Das verstößt direkt gegen den Qualitätsmaßstab in `docs/fabric-ui.md:83, 144` („Destruktive Aktionen (Abnehmen, Verwerfen, Agent löschen) nur nach Bestätigung im Dialog“). Zudem fehlt im Posteingang die im Dialog vorhandene Option `Nur PR öffnen` (`heddle accept --pr-only`).
  - **Keine Diff- und Nachweis-Prüfung im Posteingang (`views/inbox.js:23-28`):** Obwohl `heddle diff ID --json` bereits `commits` und `proofs` (die angehängten Nachweis-Screenshots!) mitliefert, zeigt `reviewPanel` nur die nackten Dateinamen mit `+`/`−` — die Dateizeilen sind nicht klickbar, um den Diff zu lesen, und Nachweis-Screenshots werden nicht angezeigt.
  - **Kein `Abbrechen` beim Zurückweisen (`views/inbox.js:29, 35-46`):** Klickt der Nutzer einmal auf `Zurückweisen…`, klappt das Textfeld `Feedback für den Umsetzer…` auf und der rote Knopf wechselt auf `Zurückweisen senden` (`posteingang-pruefung.png`), ohne dass es einen `Abbrechen`-Knopf gibt, um den Zurückweisen-Modus wieder zu verlassen.
- **Konkreter Vorschlag:**
  - `Abnehmen` in `views/inbox.js:47-56` öffnet statt des blinden Sofort-Merges den bestehenden Bestätigungsdialog (`app.modal = { kind: "accept", ticket }`, wobei `accept()` in `main.js:3647` auch `this.inboxDiff[id]?.data?.head` als gesehenen HEAD akzeptiert), sodass Merge-Ziel, zu beendende Sessions und `Nur PR öffnen` einheitlich zur Verfügung stehen.
  - Im Zustand `rejecting` (`views/inbox.js:34-46`) links neben `Zurückweisen senden` einen `Abbrechen`-Knopf (`app.inboxRejectFor = null`) rendern.
  - In `reviewPanel` (`views/inbox.js:20-28`) vorhandene Nachweis-Bilder (`state.data?.proofs` über `ui.imageGallery`) anzeigen und beim Klick auf eine Dateizeile deren Diff inline aufklappen.

#### I-12 · Seite „Posteingang“: Zeilenumbrüche/Markdown in Vorschautexten erhalten und direkte Inline-Antwort für Fragen ergänzen
- **Betroffene Seite / Ansicht:** Posteingang
- **Ort (`Datei:Zeile`):** `mods/fabric/views/inbox.js:59-141`
- **Art:** neue Funktion · **Nutzen:** hoch · **Aufwand:** M
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![posteingang-voll](../assets/ui-ideen/posteingang-voll.png) (`docs/assets/ui-ideen/posteingang-voll.png`, Ticket-Anhang `9-20261128-123828-778-98923.png`), `mods/fabric/views/inbox.js:90-96, 110-139`.
  - **Verstümmelte Markdown-Texte (`views/inbox.js:91-95`):** `pageRow` übergibt `model.plainMentionMarkdown(model.oneLine(entry.text, 400))` an `TextView.markdown`. Da `model.oneLine` (`model.js:1741-1744`) zuerst alle Zeilenumbrüche durch Leerzeichen ersetzt (`replace(/\s+/g, " ")`), wird jede mehrzeilige Rückfrage oder Übergabe mit Aufzählungspunkten (im Screenshot `posteingang-voll.png` bei `T-3`: `- Option A: veraltet - Option B: ungültig (main bewegt)`) zu einer einzigen unformatierten Textzeile flachgedrückt.
  - **Fehlende Inline-Aktion für Fragen (`views/inbox.js:110-139`):** Während `review`-Einträge (`Änderungen`), `decision`/`lesson`-Karten (`Übernehmen`/`Ablehnen`), Fehlstarts (`Erneut starten`) und Alarme (`Quittieren`) direkt auf der Seite `Posteingang` abgearbeitet werden können, zwingt jede `Frage` (`entry.kind === "question"`) den Menschen zum Seitenwechsel ins Ticket-Detail und anschließend zurück in den Posteingang.
- **Konkreter Vorschlag:**
  - In `views/inbox.js:94` auf `model.oneLine` vor `plainMentionMarkdown` verzichten und stattdessen einen Helfer `model.previewLines(entry.text, { maxLines: 3, maxChars: 360 })` nutzen, der Zeilenumbrüche für `TextView.markdown` erhält und am Ende sauber mit `…` kürzt.
  - Für `entry.kind === "question"` in `pageRow` (`views/inbox.js:110-139`) einen Knopf `Antworten…` anbieten, der unter der Frage ein kompaktes Antwortfeld (vorbelegt mit `@${entry.from} `, absendbar per `⌘⏎` oder `Senden`-Knopf über `heddle comment`) aufklappt.

---

### 4.5 Seitenleiste mit Fabric-Gruppen (`I-13` bis `I-14`)

#### I-13 · Seitenleiste: Fenster-Öffnen-Knopf im Kopf, Team-Platzhalter in ruhigen Fabrics und sanftes Aufheben des Fabric-Filters
- **Betroffene Seite / Ansicht:** Seitenleiste (`fabric-agents`)
- **Ort (`Datei:Zeile`):** `mods/fabric-sidebar/main.js:123-137, 199-214, 223-253, 677-733`, `mods/fabric-sidebar/model.js:251-254, 617-634`
- **Art:** Bedienablauf · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![seitenleiste-fabrics](../assets/ui-ideen/seitenleiste-fabrics.png) (`docs/assets/ui-ideen/seitenleiste-fabrics.png`, Ticket-Anhang `19-20261128-130006-306-44064.png`), ![board-voll](../assets/ui-ideen/board-voll.png) (`docs/assets/ui-ideen/board-voll.png`, Ticket-Anhang `18-20261128-124512-765-98923.png`, linke Seitenleiste), `mods/fabric-sidebar/main.js:123-137, 199-214, 223-253, 677-733`, `mods/fabric-sidebar/model.js:251-254, 617-634`.
  - **Fehlender Fenster-Knopf im Seitenleisten-Kopf (`fabric-sidebar/main.js:677-733`):** `docs/fabric-ui.md:13, 169` legt fest: „Knopf in jedem Panel-Kopf“ und „Jede Funktion mit Taste ist auch als sichtbarer Knopf erreichbar … Das gilt für: Fabric-Fenster öffnen/schließen“. Im Kopf der Seitenleiste (`Fabric 0` in `seitenleiste-fabrics.png` bzw. `Fabric 1` in `board-voll.png`) gibt es jedoch keinen Knopf zum Öffnen des Fabric-Fensters; ist der Posteingang leer (`inbox === 0`, Badge ausgeblendet), lässt sich das Fenster aus der Seitenleiste nur über das Filter-Icon einer Fabric öffnen (was gleichzeitig ungewollt `fabric.scope` setzt!).
  - **Teams ohne laufende Terminals verschwinden in aufgeklappten Fabrics (`fabric-sidebar/model.js:253`, `main.js:123-137, 223-251`):** `stoppedOrchestrator(t, team)` (`main.js:123-137`) ist dafür gebaut, einen nicht laufenden Team-Orchestrator als gedimmten Platzhalter `"Orchestrator · gestoppt"` anzuzeigen (so verlangt es auch `docs/fabric-ui.md:18`: „Aufgeklappt hängen an einer Baumlinie die Orchestratoren (Sprite, Teamname; nicht laufend als gedimmter Platzhalter ‚gestoppt‘)“). Weil `model.fabricRows` in `model.js:253` aber Teams ohne laufendes Terminal mit `if (groupNodes.length === 0) continue;` verwirft, erscheint `stoppedOrchestrator` in ruhigen Teams nie — stattdessen zeigen die aufgeklappten Fabrics `standard` und `elric_dev` in `seitenleiste-fabrics.png` (obwohl ihnen die Teams `herdr-app` bzw. `elricdev` gehören) sowie `privat` in `board-voll.png` (obwohl Team `labor` dazugehört) lediglich `"Keine aktiven Sitzungen"`.
  - **Filter-Knopf erzwingt beim Aufheben des Filters Seitenwechsel aufs Board (`fabric-sidebar/main.js:209-213`):** Ein Klick auf `#fabric-sidebar-filter-${fabric.name}` ruft immer `openRoute({ page: "board" })` auf — selbst dann, wenn der Nutzer den aktiven Filter nur **aufheben** (`active === true`) will oder im offenen Fabric-Fenster gerade auf `Tickets`, `Statistik` oder `Team` arbeitet.
- **Konkreter Vorschlag:**
  - Rechts in der Kopfzeile `Fabric` (`mods/fabric-sidebar/main.js:677-733`) einen Icon-Knopf `external` / `fabric` mit Tooltip `"Fabric-Fenster öffnen (⌘⇧F)"` (`openRoute(shared("fabric.route") ?? { page: "board" })`) ergänzen.
  - In `fabricSections` (`mods/fabric-sidebar/model.js:617-634`) für alle Teams aus `index.teams`, die noch keine laufende Gruppe in `visible` haben, einen Eintrag `{ name: team.name, orchestrator: null, rows: [], count: 0 }` einfügen, sodass aufgeklappte Fabrics ihre Teams vertragstreu mit `stoppedOrchestrator` (klickbar -> öffnet `Team` im Fenster) zeigen.
  - In `fabricHeader` (`mods/fabric-sidebar/main.js:209-213`) beim Aufheben des Filters (`active === true`) nur `setShared("fabric.scope", "")` setzen (ohne das Fenster aufs Board umzuleiten) und beim Setzen des Filters ein bereits geöffnetes Fenster auf seiner aktuellen Seite belassen.

#### I-14 · Seitenleiste: Aktiv-/Ticket-Pillen auch im eingeklappten Zustand zeigen, Pause-Zustand einblenden und Token bereinigen
- **Betroffene Seite / Ansicht:** Seitenleiste (`fabric-agents`)
- **Ort (`Datei:Zeile`):** `mods/fabric-sidebar/main.js:40-49, 144, 166, 191-204, 234, 247, 672-775`
- **Art:** Aufräumen · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![board-voll](../assets/ui-ideen/board-voll.png) (`docs/assets/ui-ideen/board-voll.png`, Ticket-Anhang `18-20261128-124512-765-98923.png`, linke Seitenleiste), ![seitenleiste-fabrics](../assets/ui-ideen/seitenleiste-fabrics.png) (`docs/assets/ui-ideen/seitenleiste-fabrics.png`, Ticket-Anhang `19-20261128-130006-306-44064.png`), ![einstellungen-pause](../assets/ui-ideen/einstellungen-pause.png) (`docs/assets/ui-ideen/einstellungen-pause.png`, Ticket-Anhang `15-20261128-124309-483-98923.png`), `mods/fabric-sidebar/main.js:40-49, 144, 166, 191-204, 234, 247`.
  - **Signalverlust bei eingeklappten Fabrics (`fabric-sidebar/main.js:191-198`):** Die farbigen Pillen `● N` (`t.working`) und `N` (`t.accent`) werden mit `.when(!collapsed && ...)` nur angezeigt, wenn die Fabric aufgeklappt ist. Klappt der Nutzer eine Fabric ein (in der linken Seitenleiste von `board-voll.png` bei `elric_dev` zu sehen), verschwinden die Pillen und der `32 px` hohe Kopf (`h(32)`) quetscht Name und graue Unterzeile (`1 Team · ruhig`) übereinander, sodass man einer eingeklappten Fabric nicht mehr auf einen Blick ansieht, ob darin Agenten arbeiten oder Tickets offen sind.
  - **Fehlende Pause-Anzeige (`fabric-sidebar/main.js:40-49, 677-733`):** Ist die Fabric über `heddle pause` pausiert (`einstellungen-pause.png`), liest `normalizeIndex` in `fabric-sidebar/main.js:40-49` `raw?.paused` nicht aus und zeigt bei geschlossenem Fabric-Fenster in der Seitenleiste keinerlei Hinweis, dass Wächter, Orchestrator und Agenten pausiert sind.
  - **Neue Rohzahlen (`fabric-sidebar/main.js:144, 166, 204, 234, 247`):** Mit den Commits `158eb9d` / `8b0ac59` kamen Rohwerte außerhalb der Token (`SPACE.xs + 2`, `.h(32)`, `t.surface + "00"` statt `ALPHA.clear`, `.p(2)`, `.gap(2)`) hinzu.
- **Konkreter Vorschlag:**
  - Die Pillen für aktive Sitzungen (`● N`) und offene Tickets (`N`) in `fabricHeader` (`main.js:195-198`) unabhängig von `collapsed` anzeigen und den Kopf dadurch stets einzeilig und ruhig halten (`model.fabricSummary(fabric)` steht bereits im Tooltip Zeile `173`).
  - `paused: raw?.paused === true` in `normalizeIndex` (`main.js:40-49`) aufnehmen und in der Kopfzeile `Fabric` (`main.js:684`) bei `this.index?.paused` eine gelbe Pille `pausiert` (`t.working`, Klick öffnet `Einstellungen`) anzeigen.
  - Die Rohzahlen in `main.js:144, 166, 204, 234, 247` durch `SPACE`-, `SIZE`- und `ALPHA.clear`-Token ersetzen.

---

### 4.6 Repo-Hinzufügen-Dialog und Pause-Schalter (`I-15` bis `I-16`)

#### I-15 · Dialog „Repo hinzufügen“: Schnellauswahl bekannter Space-/Checkout-Ordner, Vorbelegung von „Ort“ und linksbündige Reiter
- **Betroffene Seite / Ansicht:** Repos · Dialog „Repo hinzufügen“
- **Ort (`Datei:Zeile`):** `mods/fabric/views/dialogs.js:645-770`, `mods/fabric/main.js:4111-4167`
- **Art:** Bedienablauf · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![dialog-repo-hinzufuegen](../assets/ui-ideen/dialog-repo-hinzufuegen.png) (`docs/assets/ui-ideen/dialog-repo-hinzufuegen.png`, Ticket-Anhang `11-20261128-123945-976-98923.png`), `mods/fabric/views/dialogs.js:645-770`, `mods/fabric/main.js:4111-4167`.
  - **Keine Auswahl aus bereits bekannten Repos (`dialogs.js:727-750`):** Während `newTeamDialog` (`dialogs.js:295-307`) und `reposBlock` (`views/team.js:291-301`) dem Nutzer alle bereits aus Herdr-Spaces und Tickets bekannten Repos (`app.repos`) zur direkten Auswahl anbieten, zeigt `repoAddDialog` unter `Ordner hinzufügen` nur ein leeres Textfeld (`z. B. ~/Projekte/app`) und den Systemdialog-Knopf `Wählen…`.
  - **Leerer `Ort` und fehlender Fokus bei `Neues Repo` (`dialogs.js:699-703, 751-767`, `main.js:4126-4129`):** Wechselt der Nutzer auf den Reiter `Neues Repo`, ist das Feld `Ort` (`repoAddParent`) leer (statt mit dem gemeinsamen Elternordner der bestehenden Repos oder Spaces vorbelegt), besitzt im Gegensatz zu `repoAddPath` und `repoAddName` keinen `on("submit")`-Handler (`main.js:4127-4129`), und beim Reiterwechsel wird kein Eingabefeld fokussiert.
  - **Überbreite Reiterleiste (`dialogs.js:692-704`):** Da `ui.tabs` als direktes Kind eines `v_flex().w_full()` ohne `items_start()` gerendert wird, streckt sich der dunkle `bg(t.chrome)`-Hintergrund von `ui.tabs` über die gesamten `532 px` Innenbreite des Dialogs, obwohl die beiden Reiter `Ordner hinzufügen` und `Neues Repo` nur ~200 px breit sind (`dialog-repo-hinzufuegen.png`).
- **Konkreter Vorschlag:**
  - Unter dem Ordnerfeld im Reiter `Ordner hinzufügen` (`dialogs.js:728-739`) bekannte, noch nicht dem gewählten Team zugeordnete Pfade aus `app.repos` als klickbare Chips (`ui.chip`, Klick füllt `app.repoAddPath`) anzeigen.
  - In `openRepoAdd` (`main.js:4126-4129`) `repoAddParent` mit dem Elternordner des ersten bekannten Repos vorbelegen, `on("submit")` ergänzen und beim Klick auf den Reiter `Neues Repo` (`dialogs.js:699-703`) `repoAddName` (bzw. `repoAddParent`) fokussieren.
  - `ui.tabs` in `dialogs.js:692` in `h_flex().w_full().items_center().child(ui.tabs(...))` fassen (oder `self_start()` in `ui.tabs` setzen), damit der Reiter-Rahmen bündig um die Reiter schließt.

#### I-16 · Einstellungen & Autopilot: Bestätigungsdialog vor „Fabric pausieren“ bei laufenden Sessions, Pause-Hinweis im Autopilot-Popover und bündiges 3-Karten-Raster
- **Betroffene Seite / Ansicht:** Einstellungen (`Betrieb`), Autopilot-Popover
- **Ort (`Datei:Zeile`):** `mods/fabric/views/settings.js:158-203`, `mods/fabric/main.js:1287-1292, 5361-5447`
- **Art:** Bedienablauf · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![einstellungen-pause](../assets/ui-ideen/einstellungen-pause.png) (`docs/assets/ui-ideen/einstellungen-pause.png`, Ticket-Anhang `15-20261128-124309-483-98923.png`), `mods/fabric/views/settings.js:158-203`, `mods/fabric/main.js:1287-1292, 5361-5447`.
  - **Destruktives Pausieren ohne Bestätigung (`views/settings.js:164-173`, `main.js:1287-1292`):** Laut `views/settings.js:170` beendet das Einschalten von `Fabric pausieren` (`heddle pause`) sofort den Autopiloten, den Orchestrator und alle laufenden Agenten-Sessions (im Versuch wurde der laufende Orchestrator beim Klick sofort gestoppt, `einstellungen-pause.png`). Trotz dieser destruktiven Wirkung löst ein einziger Klick auf den Schalter ohne Bestätigungsdialog `heddle pause` aus (Widerspruch zu `docs/fabric-ui.md:144`).
  - **Fehlende Verknüpfung im Autopilot-Popover (`main.js:5361-5447`):** Ist die Fabric pausiert (`this.index?.paused === true`), zeigt die Autopilot-Lampe in der Kopfleiste nur `"Autopilot aus"` oder `"Autopilot reagiert nicht"` (`einstellungen-pause.png`), und das Autopilot-Popover bietet sogar die Start-Knöpfe (`bis morgen 08:00`, `bis heute 23:59`, `bis alles fertig`) an, obwohl unter aktiver Fabric-Pause nichts geweckt oder gestartet wird.
  - **Asymmetrischer Umbruch der oberen drei Karten (`views/settings.js:196-199`):** Die drei Karten `Daten`, `Kosten` und `Fabric` haben `flex_1().min_w(280)` bei `gap(S.m)` (`12 px`), brauchen für eine Dreierreihe also mindestens `3 × 280 + 2 × 12 = 864 px`. Da der Inhaltsbereich des Standardfensters nach Abzug von Sidebar (`208 px`) und Padding (`32 px`) genau `860 px` breit ist, fehlen `4 px`, sodass die dritte Karte (`Fabric`) auf eine eigene volle Zeile umbricht (`einstellungen-pause.png`).
- **Konkreter Vorschlag:**
  - Beim Einschalten von `Fabric pausieren` (`on === true` in `main.js:1287`), sofern live Orchestrator- oder Agenten-Terminals laufen, einen Bestätigungsdialog öffnen, der die zu beendenden Sessions nennt (analog zu `acceptDialog`/`dropDialog` in `dialogs.js:152, 190`).
  - Im Autopilot-Popover (`main.js:5361-5447`) bei `this.index?.paused` die Start-Knöpfe sperren und einen Hinweis `"Fabric ist pausiert"` mit Knopf `Fortsetzen` (`this.setPaused(false, cx)`) anzeigen.
  - In `views/settings.js:197-199` `min_w(260)` statt `min_w(280)` setzen (`3 × 260 + 24 = 804 px <= 860 px`), damit die drei Karten im Standardfenster sauber nebeneinander in einer Reihe stehen.

---

### 4.7 Übergreifende Verbesserungen an Rahmen, Sidepanels und Bestandsseiten (`I-17` bis `I-26`)

#### I-17 · Kopfleiste: Globales Suchfeld (`/`) kontextsensitiv an die aktive Seite binden statt auf 12 Ansichten wirkungslos zu rendern
- **Betroffene Seite / Ansicht:** Fenster-Kopfleiste (alle Seiten)
- **Ort (`Datei:Zeile`):** `mods/fabric/main.js:310-315, 1693-1697, 1733-1741, 5101-5121`
- **Art:** Bedienablauf · **Nutzen:** hoch · **Aufwand:** M
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![befehle-voll](../assets/ui-ideen/befehle-voll.png) (`docs/assets/ui-ideen/befehle-voll.png`), ![posteingang-voll](../assets/ui-ideen/posteingang-voll.png) (`docs/assets/ui-ideen/posteingang-voll.png`), ![einstellungen-pause](../assets/ui-ideen/einstellungen-pause.png) (`docs/assets/ui-ideen/einstellungen-pause.png`), `mods/fabric/main.js:310-315, 1693-1697, 1733-1741, 5101-5121`.
  - Das Suchfeld `"Tickets durchsuchen…"` (`this.search`, fokussierbar über `/`) steht in der oberen Kopfleiste auf sämtlichen 14 Ansichten des Fensters, wird aber nur in `this.filters()` (`main.js:1735`) für `Board` und `Tickets` ausgewertet. Tippt der Nutzer auf `Posteingang`, `Workflows`, `Pipelines`, `Statistik`, `Fabrics`, `Team`, `Repos`, `Prompts`, `Vorlagen`, `Befehle`, `Einstellungen` oder `Ticket-Detail` in dieses Feld, geschieht auf der geöffneten Seite nichts; auf `Befehle` (`befehle-voll.png`) und `Pipelines` stehen sogar zwei Suchfelder übereinander.
- **Konkreter Vorschlag:**
  - Das Kopfleisten-Suchfeld kontextsensitiv nutzen: Auf `Board` und `Tickets` filtert es Tickets; auf `Posteingang` filtert es die Posteingangs-Einträge und Vorschlagskarten nach Ticket/Text/Absender; auf `Befehle` steuert es die Befehlssuche (wodurch das doppelte Suchfeld in `views/commands.js:44` entfällt); auf allen übrigen Seiten springt `Enter` im Suchfeld direkt auf die gefilterte Seite `Tickets` (bzw. bei exakter Ticket-ID `T-…` direkt in das Ticket) und ein `×`-Knopf leert das Suchfeld.

#### I-18 · Fenster-Navigation: Unterscheidbare Icons für „Vorlagen“ und „Befehle“ sowie Gruppierung der 11 Navigationspunkte
- **Betroffene Seite / Ansicht:** Fenster-Navigation (breit und kompakt)
- **Ort (`Datei:Zeile`):** `mods/fabric/main.js:35-47, 5040-5047, 5064-5082`
- **Art:** Aufräumen · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![board-voll](../assets/ui-ideen/board-voll.png) (`docs/assets/ui-ideen/board-voll.png`, Ticket-Anhang `18-20261128-124512-765-98923.png`), `mods/fabric/main.js:35-47, 5040-5082`.
  - In `NAV` (`main.js:35-47`) nutzen `Pipelines` (`40`) und `Befehle` (`45`) identisch `icon: "terminal"`, und `Prompts` (`43`) und `Vorlagen` (`44`) identisch `icon: "prompt"`. Im kompakten Modus (`< 760 px`, `compactNav` in `main.js:5064-5082`), in dem alle 11 Punkte nur noch als Icons ohne Text nebeneinander stehen, sind diese beiden Seitenpaare optisch nicht zu unterscheiden. Zudem stehen alle 11 Seiten im breiten Modus als ungegliederte Liste untereinander.
- **Konkreter Vorschlag:**
  - Für `templates` (`Vorlagen`) und `commands` (`Befehle`) eigene Icons (`mods/fabric/icons/template.svg` und `command.svg`) anlegen und die 11 Navigationspunkte im breiten Modus durch zwei dezente `1 px`-Trennlinien (`t.border`) in drei logische Gruppen teilen: *Arbeit* (`Posteingang`, `Board`, `Tickets`), *Betrieb* (`Workflows`, `Pipelines`, `Statistik`) und *Konfiguration* (`Fabrics`, `Prompts`, `Vorlagen`, `Befehle`, `Einstellungen`).

#### I-19 · Sidepanel „Tickets“: Durch `compact: true` verschluckten Untertitel, fehlende Suche/Fabric-Filter und toten Baustein `ui.stageRow` bereinigen
- **Betroffene Seite / Ansicht:** Sidepanel Tickets (`views/tickets-page.js` mit `panel: true`)
- **Ort (`Datei:Zeile`):** `mods/fabric/views/tickets-page.js:47-122`, `mods/fabric/ui.js:173, 665-742, 1185-1198`, `docs/fabric-ui.md:14`
- **Art:** Aufräumen · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![seitenleiste-fabrics](../assets/ui-ideen/seitenleiste-fabrics.png) (`docs/assets/ui-ideen/seitenleiste-fabrics.png`, Ticket-Anhang `19-20261128-130006-306-44064.png`, rechte Fensterseite), `mods/fabric/views/tickets-page.js:47-122`, `mods/fabric/ui.js:173, 665-742, 1185-1198`.
  - **Untertitel wird für `panel` gebaut, aber durch `compact: true` immer unterdrückt (`views/tickets-page.js:82-85` vs. `ui.js:173`):** In `views/tickets-page.js:82-84` baut `renderTicketsPage` eigens für `panel === true` den Untertitel `` `${open} offen · ${review} in Prüfung${app.fabricScope ? ` · ${app.fabricScope}` : ""}` ``, übergibt aber in der Zeile darunter (`85`) `compact: app.compact || panel` (`true`!) an `ui.header`. In `mods/fabric/ui.js:173` blendet `ui.header` den `subtitle` mit `.when(Boolean(subtitle) && !compact, ...)` jedoch bei `compact === true` immer aus (`seitenleiste-fabrics.png` oben rechts: unter `Tickets` fehlt der Untertitel komplett).
  - **Suche und Fabric-Filter fehlen im Sidepanel trotz Spezifikation (`docs/fabric-ui.md:14` vs. `views/tickets-page.js:87`):** `docs/fabric-ui.md:14` spezifiziert für `Panel tickets`: „Filter (Fabric-Filter, Zuständig, Repo, Verworfen, Suche)“. Im Sidepanel (`panel: true`) rendert `ui.fabricFilters` (`ui.js:665-742`) jedoch nur `Zuständig`, `Repo` und (auf eine eigene zweite Zeile umgebrochen, `seitenleiste-fabrics.png`) `Verworfen` — weder das Suchfeld (`app.search` sitzt nur im Hauptfenster `main.js:5101-5109`) noch der Fabric-Selektor (`app.fabricScopeControl`) sind im Sidepanel vorhanden.
  - **Toter Code `ui.stageRow` (`mods/fabric/ui.js:1185-1198`):** Nach dem Wegfall von `views/tickets.js` (Commit `f42c2d6`) hat `export function stageRow` in `mods/fabric/ui.js:1185-1198` keinen einzigen Aufrufer mehr im Repository.
- **Konkreter Vorschlag:**
  - In `views/tickets-page.js:85` den `subtitle` im Sidepanel sichtbar lassen (oder als kompakte Info-Zeile neben die Filter setzen) und im Sidepanel (`panel === true`) in die Filterleiste ein kompaktes Suchfeld (`ui.input(t, app.search)`) sowie ab 2 Fabrics `app.fabricScopeControl(t, cx)` aufnehmen, sodass `docs/fabric-ui.md:14` erfüllt ist.
  - Den ungenutzten Baustein `ui.stageRow` (`mods/fabric/ui.js:1185-1198`) entfernen.

#### I-20 · Ticket-Detail: „Zurück“/`Esc` zur tatsächlichen Herkunftsseite führen, entschiedene Karten einklappen und „Basis“-Feld gegen Datenverlust sichern
- **Betroffene Seite / Ansicht:** Ticket-Detail (`views/ticket.js`)
- **Ort (`Datei:Zeile`):** `mods/fabric/views/ticket.js:58-71, 444-471, 880, 991-1014`, `mods/fabric/main.js:155-158, 867-869, 1395-1422, 1689, 1743-1795`
- **Art:** Bedienablauf · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![ticket-detail-voll](../assets/ui-ideen/ticket-detail-voll.png) (`docs/assets/ui-ideen/ticket-detail-voll.png`, Ticket-Anhang `13-20261128-124105-903-98923.png`), `mods/fabric/views/ticket.js:58-71, 444-471, 880`, `mods/fabric/main.js:155-158, 867-869, 1395-1422, 1689, 1743-1795`.
  - **Starrer Rücksprung zur Tabelle `Tickets` (`views/ticket.js:62, 70`, `main.js:1689`):** Öffnet der Nutzer ein Ticket aus dem `Posteingang`, vom `Board`, aus `Pipelines` oder aus `Statistik` und klickt oben rechts auf `Zurück` oder drückt `Esc`, landet er immer hart auf `app.navigate("tickets", {}, cx)` statt auf der Seite, von der er kam.
  - **`Zu entscheiden` verdrängt Beschreibung und Verlauf komplett aus dem Sichtfeld (`views/ticket.js:444-471`):** Schon bei zwei Karten in `decisionsSection` nehmen die Karten zusammen mit Kopf, Titelzeile, Kommentarfeld und Aktionsleiste 100 % der normalen Fensterhöhe ein (`ticket-detail-voll.png`), sodass weder die Ticket-Beschreibung noch der Verlauf sichtbar sind. Weil `decisionsSection` auch sämtliche bereits entschiedenen Karten dauerhaft voll ausgeklappt lässt, bleibt diese Verdrängung selbst nach der Entscheidung bestehen.
  - **Stiller Verlust von Änderungen im Feld `Basis` (`views/ticket.js:880`, `main.js:155-158, 867-869, 1743-1795`):** Das Textfeld `Basis` speichert nur bei `Enter` (`on("submit")`), ist aber weder in `dirtySections()` noch in `saveActive()` (`⌘S`) enthalten und wird beim nächsten `readOnce()` (`main.js:867-869`), sobald das Feld den Fokus verliert (`!this.fieldFocused`), still mit `this.ticket.base` überschrieben.
- **Konkreter Vorschlag:**
  - In `navigate()` (`main.js:1395`) vor dem Wechsel auf `page === "ticket"` die aktuelle Nicht-Ticket-Route in `this.returnRoute` speichern und bei `Zurück` (`ticket.js:62, 70, 997, 1012`) sowie `Esc` (`main.js:1689`) zu `this.returnRoute ?? { page: "tickets" }` zurückkehren (Button-Tooltip: `"Zurück zu ${model.pageWord(returnPage)} (Esc)"`).
  - In `decisionsSection` (`ticket.js:444-471`) bereits entschiedene Karten (`card.status !== "open"`) standardmäßig einklappen und erst über einen Klick auf den Chip `${decided} entschieden` (`ticket.js:460`) auf-/zuklappen.
  - `this.baseInput` in `dirtySections()` (`main.js:1758`), `saveActive()` (`main.js:1743`), `saveDirty()` (`main.js:1811`) und `discardDirty()` (`main.js:1828`) aufnehmen und bei Abweichung von `ticket.base` rechts neben dem Label `Basis` einen kleinen `Speichern`-Knopf zeigen.
#### I-21 · Ticket-Detail: Datei-Diff mit Zeilennummern, Hunk-/Zeilenhintergrund und Dateinavigation aufwerten
- **Betroffene Seite / Ansicht:** Ticket-Detail (`Änderungen`)
- **Ort (`Datei:Zeile`):** `mods/fabric/views/ticket.js:218-290, 338-393`
- **Art:** neue Funktion · **Nutzen:** mittel · **Aufwand:** M
- **Heutiges Problem & Beleg:**
  - **Beleg:** `mods/fabric/views/ticket.js:218-290, 338-393`.
  - In `diffLine` (`views/ticket.js:247-262`) werden Diff-Zeilen als reiner farbiger Text ohne Zeilennummern, ohne Hunk-Abgrenzung (`@@ -a,b +c,d @@`) und ohne flächige Tönung gerendert (`+`- und `-`-Zeilen unterscheiden sich nur über die Textfarbe, sodass eingerückte oder leere geänderte Zeilen kaum erkennbar sind). Zudem hat die Dateiliste (`changesFiles`, `ticket.js:218-245`) keine Maximalhöhe, während das Diff-Fenster starr auf `max_h(320)` (`ticket.js:276`) begrenzt ist.
- **Konkreter Vorschlag:**
  - In `changesDiff` / `diffLine` (`views/ticket.js:247-285`) die Zeilennummern (Alt/Neu) aus den `@@`-Hunk-Headern berechnen und links in einer Tabellenziffern-Spalte (`t.dim`) anzeigen; `+`-Zeilen mit `bg(t.done + ui.ALPHA.faint)`, `-`-Zeilen mit `bg(t.blocked + ui.ALPHA.faint)` und `@@`-Zeilen mit `bg(t.accent + ui.ALPHA.faint)` hinterlegen.
  - `changesFiles` (`views/ticket.js:221`) ab mehr als 8 Dateien auf `max_h(196).overflow_y_scrollbar()` begrenzen und im Kopf von `changesDiff` (`ticket.js:269-272`) zwei kleine Icon-Knöpfe (`↑` / `↓`) zum schnellen Blättern zwischen den geänderten Dateien ergänzen.

#### I-22 · Seite „Workflows“: „Neuer Workflow“-Aktion im Leerzustand, „Starten“-Knopf (`heddle flow run`) im UI und Plural-Korrektur
- **Betroffene Seite / Ansicht:** Workflows
- **Ort (`Datei:Zeile`):** `mods/fabric/views/workflows.js:163, 188-272, 1053-1083, 1098`, `mods/fabric/main.js:3095-3111`
- **Art:** neue Funktion · **Nutzen:** hoch · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![workflows-voll](../assets/ui-ideen/workflows-voll.png) (`docs/assets/ui-ideen/workflows-voll.png`, Ticket-Anhang `16-20261128-124353-992-98923.png`), ![workflows-kein-lauf](../assets/ui-ideen/workflows-kein-lauf.png) (`docs/assets/ui-ideen/workflows-kein-lauf.png`, Ticket-Anhang `17-20261128-124437-326-98923.png`), `mods/fabric/views/workflows.js:163, 188-272, 1053-1083, 1098`.
  - **Builder im Leerzustand unerreichbar (`views/workflows.js:1053-1063`):** Existiert noch keine Workflow-Definition (`0 Workflows` in `workflows-voll.png`), bricht `detail()` in `workflows.js:1059-1062` vor dem Rendern von `head()` (`workflows.js:188-272`, wo der einzige `+ Neu`-Knopf `#fabric-flow-new` sitzt) mit einem `ui.emptyState` ohne `action`-Knopf ab. Der Nutzer hat auf der gesamten Seite keinen einzigen Knopf, um den ersten Workflow im Builder anzulegen.
  - **Kein Knopf zum Starten eines Workflows (`views/workflows.js:244-270, 1079-1082`):** Existiert ein Workflow ohne Lauf (`workflows-kein-lauf.png`), verweist `workflows.js:1081` auf die Kommandozeile (``"Für diesen Workflow gibt es noch keinen Lauf. `heddle flow run <name>` startet einen."``), und auch im Detail-Header (`workflows.js:244-270`) gibt es zwar `Pause` und `Abbrechen`, aber keinen Knopf **„Starten“** (Widerspruch zu `docs/fabric-ui.md:3`: „Niemand muss dafür ins Terminal“).
  - **Grammatikfehler im Seitenkopf (`views/workflows.js:1098`):** Bei genau einem Workflow steht rechts im Seitenkopf `1 Workflows · 0 aktiv`, während links darunter (`workflows.js:163`) korrekt `1 Workflow` steht (`workflows-kein-lauf.png`).
- **Konkreter Vorschlag:**
  - Im Leerzustand `"Keine Workflows"` (`views/workflows.js:1059-1062`) als `action` sowie rechts im Seitenkopf (`workflows.js:1095-1107`) einen Knopf `Neuer Workflow` (`app.newFlowBuilder(cx)`) ergänzen.
  - In `head()` (`views/workflows.js:244`) und als `action` im Leerzustand `"Kein Lauf"` (`workflows.js:1079-1082`) einen Knopf `Starten` (`icon: "play"`, ruft `app.runFlow(definition.name, cx)` -> `heddle flow run <name> --from=mensch` auf) einbauen.
  - In `views/workflows.js:1098` `${flows.length} Workflow${flows.length === 1 ? "" : "s"} · ${active} aktiv` schreiben.

#### I-23 · Board & Tickets-Tabelle: Warnfarbe für `stockt seit …`, Ein-Klick-Filter „Wartet auf mich“ und vorhandenes `stageOptions()` in der Tabelle nutzen
- **Betroffene Seite / Ansicht:** Board, Tickets-Tabelle
- **Ort (`Datei:Zeile`):** `mods/fabric/views/board.js:60-87, 156-177`, `mods/fabric/views/tickets-page.js:26, 47-88`, `mods/fabric/ui.js:665-742`, `mods/fabric/model.js:336-347, 2464-2466`
- **Art:** Bedienablauf · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![board-voll](../assets/ui-ideen/board-voll.png) (`docs/assets/ui-ideen/board-voll.png`, Ticket-Anhang `18-20261128-124512-765-98923.png`), `mods/fabric/views/board.js:156-177`, `mods/fabric/views/tickets-page.js:26, 47-88`, `mods/fabric/ui.js:665-742`, `mods/fabric/model.js:2464-2466`.
  - **`stockt seit …` in Info-Blau statt Warnfarbe (`views/board.js:158-162`):** Auf Karte `T-3` (`board-voll.png`) stehen `wartet auf dich` und `stockt seit 6 min` beide in exakt demselben Akzent-Blau (`t.accent`), sodass ein steckengebliebener Agent optisch nicht als Warnung (`t.working`) auffällt. Auf Karte `T-5` (`board.js:177`) und in der Tabelle (`tickets-page.js:26`) wird der System-Platzhalter `"Nicht zugewiesen"` bereits bei Standardfensterbreite zu `"Nicht zugewie..."` abgeschnitten.
  - **Fehlender `Wartet auf mich`- und Status-Filter (`ui.js:665-742`, `model.js:2464-2466`):** In `ui.filterBar` fehlt ein schneller Filter `Wartet auf mich` (`waiting.includes("mensch") || status === "review"`). Zudem ist `model.stageOptions()` in `mods/fabric/model.js:2464-2466` (`"Alle Stufen"`, `"Entwurf"`, …) bereits fertig implementiert, wird aber in `views/tickets-page.js` nirgends eingebunden.
- **Konkreter Vorschlag:**
  - Den `stockt seit …`-Chip in `views/board.js:160` mit `t.working` (Gelb/Amber) einfärben und in `board.js:177` sowie `tickets-page.js:26` `"offen"` statt des abschneidenden `"Nicht zugewiesen"` verwenden.
  - In `ui.filterBar` (`ui.js:665-742`) einen Filter-Schalter/Chip `Wartet auf mich` und auf der Seite `Tickets` (`views/tickets-page.js:87`) das Stufen-Dropdown aus `model.stageOptions()` einbinden.
#### I-24 · Seite „Repos“: Dateien im Wissensordner (`Wissen`) im UI ansehen/bearbeiten und Werkzeugleiste sauber gruppieren
- **Betroffene Seite / Ansicht:** Repos (`Prüfskript`, `Wissen`)
- **Ort (`Datei:Zeile`):** `mods/fabric/views/repos.js:106-144, 195-264`
- **Art:** neue Funktion · **Nutzen:** mittel · **Aufwand:** M
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![repos-fabric-filter](../assets/ui-ideen/repos-fabric-filter.png) (`docs/assets/ui-ideen/repos-fabric-filter.png`, Ticket-Anhang `12-20261128-124022-482-98923.png`), `mods/fabric/views/repos.js:106-144, 195-264`.
  - **Wissensdateien sind im UI eine Einbahnstraße (`views/repos.js:106-125`):** Im Reiter `Wissen` kann der Nutzer zwar Dateien per Drag & Drop ablegen oder über `Notiz` Markdown-Notizen im Wissensordner (`.fabric/knowledge/`) anlegen und über das Papierkorb-Icon löschen, aber die Zeilen in `knowledgeRow` haben **keinen `onClick`-Handler** — man kann eine angelegte Notiz oder ein Bild im UI weder öffnen noch lesen.
  - **Verwaister `Verwerfen`-Knopf durch Einzelumbruch (`views/repos.js:197-264`):** Im Reiter `Prüfskript` liegen die Reiterleiste (`Prüfskript | Lernnotizen | Steckbrief | Wissen`) und die drei einzelnen Knöpfe `Jetzt testen`, `Speichern` und `Verwerfen` lose in einer `h_flex().flex_wrap()`. Bei Standardfensterbreite (`repos-fabric-filter.png`) passen `Jetzt testen` und `Speichern` noch rechts neben die Reiter, während `Verwerfen` allein in eine zweite Zeile ganz nach links unter den ersten Reiter rutscht.
- **Konkreter Vorschlag:**
  - In `knowledgeRow` (`views/repos.js:106-125`) Klicks auf Bilddateien mit `app.openImage({ path, alt: file.name })` in der Lightbox und Klicks auf Markdown-/Textdateien in einer Vorschau-/Editor-Ansicht unter der Liste (oder im Notiz-Dialog) öffnen.
  - In `views/repos.js:211-264` die Aktionsknöpfe rechts neben `.child(div().flex_1())` in eine gemeinsame `h_flex().flex_none().gap(S.s).items_center()`-Gruppe fassen, damit `Jetzt testen`, `Speichern` und `Verwerfen` immer zusammenbleiben.

#### I-25 · Seite „Pipelines“ & Sidepanel „Zeitverlauf“: Schnellfilter nach Lauf-Zustand, Log-Kopieren und kontexttreuer Fenstersprung
- **Betroffene Seite / Ansicht:** Pipelines, Sidepanel Zeitverlauf
- **Ort (`Datei:Zeile`):** `mods/fabric/views/pipelines.js:70-119, 164-209`, `mods/fabric/views/timeline.js:11-39, 101-106`
- **Art:** neue Funktion · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** `mods/fabric/views/pipelines.js:70-119, 164-209`, `mods/fabric/views/timeline.js:11-39, 101-106`.
  - **Kein Filter auf rote Läufe und kein Log-Kopieren in `Pipelines` (`views/pipelines.js:103-117, 164-209`):** Bei 50+ Prüfläufen in der linken Liste gibt es keinen Filter-Umschalter (`Alle | Rot | Grün`), um fehlgeschlagene Läufe herauszufiltern, und im Schritt-Log (`logPanel`, `pipelines.js:177-192`) fehlt neben dem Suchfeld ein Knopf zum Kopieren der Log-Ausgabe.
  - **Starrer Board-Sprung im `Zeitverlauf` (`views/timeline.js:101-106`):** Ist im Sidepanel `Zeitverlauf` der Reiter eines konkreten Tickets aktiv (`!all && selected`), öffnet ein Klick auf den Header-Knopf `#fabric-timeline-open` (`Im Fenster öffnen`) trotzdem starr `{ page: "board" }` statt `{ page: "ticket", id: selected }`.
- **Konkreter Vorschlag:**
  - In `leftPane` von `views/pipelines.js:103-117` kompakte Filter-Tabs (`Alle`, `Rot`, `Grün`) und in `logPanel` (`pipelines.js:177-192`) einen `Kopieren`-Icon-Knopf (`app.copyText`) für die sichtbaren Logzeilen ergänzen.
  - In `views/timeline.js:105` `app.openInWindow(!all && selected ? { page: "ticket", id: selected } : { page: "board" }, clickCx)` aufrufen.

#### I-26 · Toasts & Seite „Team“: Sammel-Toast zum Posteingang verlinken, Blaupausen-Zeilen klickbar machen und „Verwerfen“ an Teamkarten ergänzen
- **Betroffene Seite / Ansicht:** Toasts (`fabric-toast`), Team
- **Ort (`Datei:Zeile`):** `mods/fabric-toast/main.js:21-34, 62-69`, `mods/fabric/main.js:1281-1283`, `mods/fabric/views/team.js:80-115, 562-577`
- **Art:** Bedienablauf · **Nutzen:** mittel · **Aufwand:** S
- **Heutiges Problem & Beleg:**
  - **Beleg:** ![posteingang-voll](../assets/ui-ideen/posteingang-voll.png) (`docs/assets/ui-ideen/posteingang-voll.png`, Toast unten rechts), `mods/fabric-toast/main.js:21-34, 62-69`, `mods/fabric/main.js:1281-1283`, `mods/fabric/views/team.js:80-115, 562-577`.
  - **Sammel-Toast schließt sich beim Klick ohne Aktion (`main.js:1281-1283`, `fabric-toast/main.js:21-34`):** Treffen mehr als 3 neue Posteingangs-Einträge gleichzeitig ein, sendet `notifyPosteingang` (`main.js:1282`) den Sammel-Toast `"N weitere im Posteingang"` **ohne** `action`-Feld. Klickt der Nutzer auf diesen Toast, schließt `open()` (`fabric-toast/main.js:33`) lediglich das Toast-Overlay, ohne den Posteingang im Fabric-Fenster zu öffnen.
  - **Blaupausen-Zeilen nicht klickbar und Teamkarten ohne `Verwerfen` (`views/team.js:80-115, 562-577`):** Auf der Seite `Team` reagiert eine Blaupausen-Zeile (`blueprintRow`) nur auf das kleine Stift-Icon ganz rechts, nicht auf einen Klick auf die Zeile selbst. In den Teamkarten darunter (`views/team.js:562-577`) gibt es neben `Speichern` keinen `Verwerfen`-Knopf, um ungespeicherte Änderungen an einer Teamkarte zurückzunehmen (anders als in sämtlichen anderen Editoren der App).
- **Konkreter Vorschlag:**
  - In `mods/fabric-toast/main.js:22-34, 62-69` neben `action?.args?.ticket` auch Sammel-Toasts (`p.title === "Fabric · Posteingang"` bzw. `action?.args?.page === "inbox"`) mit `setShared("fabric.openRequest", { at: Date.now(), route: { page: "inbox" } }); run("fabric.open")` und sichtbarem `Öffnen`-Knopf auf die Seite `Posteingang` führen (optional flankiert durch `action: { name: "fabric.open", args: { page: "inbox" } }` in `mods/fabric/main.js:1282`).
  - In `views/team.js:80-115` `blueprintRow` mit `.cursor_pointer().hover(...).on_click((_e, cx) => app.openBlueprintDrawer("edit", blueprint, cx))` versehen und in `teamCard` (`views/team.js:562-577`) neben `Speichern` einen `Verwerfen`-Knopf (`disabled: Boolean(app.busy) || !dirty`, setzt `app.teamForms[team.name] = app.buildTeamForm(team)`) ergänzen.

---

## 5. Top-10-Rangliste (Nutzen zu Aufwand) und Umsetzungs-Bündel

### 5.1 Rangliste der 10 Ideen mit dem besten Verhältnis Nutzen zu Aufwand

Alle zehn bestplatzierten Ideen kombinieren **hohen Nutzen** mit **kleinem Aufwand (`S`)** (zehn der elf `hoch / S`-Ideen aus Abschnitt 3; die elfte `hoch / S`-Idee `I-16` folgt unmittelbar dahinter und ist in **Bündel 1** bereits enthalten):

| Rang | ID | Idee (Kurzfassung) | Nutzen | Aufwand | Begründung (Nutzen / Aufwand) | Umsetzungs-Bündel |
|---:|---|---|---|---|---|---|
| **1** | **I-01** | Render-Absturz (`InputState.new` in `render`) beim ersten Öffnen von `Fabrics` beheben | hoch | **S** | Behebt mit ~10 Zeilen Änderung einen fatalen Render-Crash auf einer Hauptnavigationsseite. | **Bündel 1** (Fabrics, Filter & Repos) |
| **2** | **I-19** | Sidepanel `Tickets` (`panel: true`): verschluckten Untertitel, fehlende Suche & Fabric-Filter ergänzen + totes `ui.stageRow` entfernen | hoch | **S** | Schließt die Vertragslücke aus `docs/fabric-ui.md:14` im neuen Sidepanel (`f42c2d6`), macht den schon gebauten Untertitel sichtbar und räumt toten Code in `ui.js` ab. | **Bündel 4** (Ticket-Detail, Sidepanel & Board) |
| **3** | **I-05** | Statistik-Karte „Prüfungen“: `pass`/`fail` und mehrdeutiges, abgeschnittenes `verworfen` korrigieren + Token | hoch | **S** | Beseitigt englische Rohwörter, eine schwere Begriffskollision (`verworfen` vs. `veraltet`) und abgeschnittenen Text in einer einzigen Datei (`views/stats.js`). | **Bündel 2** (Statistik & Workflows) |
| **4** | **I-06** | Statistik-Tagessäulen: Heutigen Tag auf der X-Achse beschriften, 1-px-Grundlinie für 0-Werte, Stapelhöhe normieren | hoch | **S** | In 14/30/90 Tagen fehlt heute ausgerechnet am aktuellen Tag (rechts) immer das Datum; 3 Zeilen Mathematik in `stats.js`/`model.js` lösen das Problem komplett. | **Bündel 2** (Statistik & Workflows) |
| **5** | **I-03** | Globaler Fabric-Filter: Posteingang-Badges, Repo-Zähler und Repo-Vorauswahl an `fabricScope` binden + Navigation scrollbar | hoch | **S** | Beseitigt widersprüchliche Zahlen (`4` vs. `0` im Posteingang, `5 Repos` vs. `1 Repo`) und verhindert abgeschnittene Navigation bei mehreren Fabrics. | **Bündel 1** (Fabrics, Filter & Repos) |
| **6** | **I-22** | `Workflows`: `Neuer Workflow`-Knopf im Leerzustand, `Starten`-Knopf (`heddle flow run`) im UI und Plural-Fix | hoch | **S** | Hebt die Sperre des Builders bei 0 Workflows auf und macht `heddle flow run` ohne Terminal-Zwang direkt im UI startbar. | **Bündel 2** (Statistik & Workflows) |
| **7** | **I-13** | Seitenleiste: Fenster-Öffnen-Knopf im Kopf, Team-Platzhalter in ruhigen Fabrics und sanftes Filter-Aufheben | hoch | **S** | Erfüllt den UI-Vertrag (`docs/fabric-ui.md:13, 18, 169`) in der neuen Seitenleiste und verhindert ungewollte Sprünge aufs Board beim Filter-Klick. | **Bündel 5** (Seitenleiste & Toasts) |
| **8** | **I-20** | Ticket-Detail: `Zurück`/`Esc` zur Herkunftsseite führen, entschiedene Karten einklappen, `Basis`-Feld sichern | hoch | **S** | Spart bei jedem Ticket-Öffnen aus Posteingang/Board/Statistik den Umweg über die Tabelle, hält Beschreibung/Verlauf sichtbar und schützt `Basis` vor Datenverlust. | **Bündel 4** (Ticket-Detail, Sidepanel & Board) |
| **9** | **I-10** | Doppelten `Posteingang`-Knopf in der Fenster-Kopfleiste entfernen | hoch | **S** | Räumt die verwirrende Doppel-Aktivierung zweier `Posteingang`-Knöpfe im selben Fenster mit minimalem Eingriff auf. | **Bündel 3** (Posteingang & Befehle) |
| **10** | **I-08** | `Befehle`: Unterbefehle unter `heddle <gruppe>` einrücken, Top-Level-Befehle abgrenzen + `×`-Knopf und `ui.emptyState` in der Suche | hoch | **S** | Verhindert in `views/commands.js`, dass Top-Level-Befehle wie `dispatch` als Unterbefehle der Vorgängergruppe (`heddle preview`) erscheinen. | **Bündel 3** (Posteingang & Befehle) |

---

### 5.2 Vorgeschlagene Umsetzungs-Tickets (Bündel) und Dateikonflikt-Übersicht

Damit bei der Umsetzung durch `zap` keine Merge-Konflikte in den Views entstehen, sind die Top-10-Ideen (zusammen mit den fachlich direkt im selben View liegenden Begleit-Ideen aus `I-01` bis `I-26`) nach **Dateigrenzen** in fünf disjunkte View-Bündel (`B-1` bis `B-5`) geschnitten:

| Bündel | Enthaltene Top-10-Ideen | Weitere Ideen im selben Dateibereich (optional mitnehmbar) | Betroffene Dateien (Code & Tests) | Dateikonflikte mit anderen Bündeln |
|---|---|---|---|---|
| **Bündel 1:**<br>Fabrics, globaler Fabric-Filter, Repo-Dialog & Pause | **`I-01`** (Rang 1)<br>**`I-03`** (Rang 5) | `I-02`, `I-04`, `I-15`, `I-16` *(11. `hoch/S`-Idee)*, `I-18`, `I-24` | `mods/fabric/views/fabrics.js`<br>`mods/fabric/views/repos.js`<br>`mods/fabric/views/dialogs.js`<br>`mods/fabric/views/settings.js`<br>`mods/fabric/main.js`<br>`mods/fabric/model.js`<br>`mods/fabric/test/model.test.mjs` | **Views sind komplett disjunkt** zu B-2, B-3, B-4, B-5.<br>Teilt `mods/fabric/main.js` und `mods/fabric/model.js` mit B-2, B-3, B-4 → **nacheinander** oder parallel zu `B-5` einplanen. |
| **Bündel 2:**<br>Statistik, Workflows & Pipelines | **`I-05`** (Rang 3)<br>**`I-06`** (Rang 4)<br>**`I-22`** (Rang 6) | `I-07`, `I-25` | `mods/fabric/views/stats.js`<br>`mods/fabric/views/workflows.js`<br>`mods/fabric/views/pipelines.js`<br>`mods/fabric/views/timeline.js`<br>`mods/fabric/main.js` *(nur `runFlow`)*<br>`mods/fabric/model.js` *(nur `report*`)*<br>`mods/fabric/test/model.test.mjs` | **Views (`stats.js`, `workflows.js`, `pipelines.js`, `timeline.js`) sind komplett disjunkt** zu allen anderen Bündeln.<br>Berührt `main.js`/`model.js` nur in den Abschnitten `Workflows`/`Statistik`. |
| **Bündel 3:**<br>Posteingang, Befehle & globale Suche | **`I-10`** (Rang 9)<br>**`I-08`** (Rang 10) | `I-09`, `I-11`, `I-12`, `I-17`, `I-26` *(Teil `main.js:1282`)* | `mods/fabric/views/inbox.js`<br>`mods/fabric/views/commands.js`<br>`mods/fabric/main.js`<br>`mods/fabric/model.js`<br>`mods/fabric/test/model.test.mjs` | **Views (`inbox.js`, `commands.js`) sind komplett disjunkt** zu allen anderen Bündeln.<br>Teilt `main.js` (`inboxButton`, `selectCommand`, `acceptFromInbox`, `notifyPosteingang`) mit B-1 und B-4. |
| **Bündel 4:**<br>Ticket-Detail, Sidepanel Tickets, Board & Team | **`I-19`** (Rang 2)<br>**`I-20`** (Rang 8) | `I-21`, `I-23`, `I-26` *(Teil `views/team.js`)* | `mods/fabric/views/tickets-page.js`<br>`mods/fabric/views/ticket.js`<br>`mods/fabric/views/board.js`<br>`mods/fabric/views/team.js`<br>`mods/fabric/ui.js`<br>`mods/fabric/main.js`<br>`mods/fabric/model.js`<br>`mods/fabric/test/model.test.mjs` | **Views (`tickets-page.js`, `ticket.js`, `board.js`, `team.js`) sind komplett disjunkt** zu allen anderen Bündeln.<br>Teilt `main.js`/`model.js` mit B-1 und B-3. |
| **Bündel 5:**<br>Seitenleiste (`fabric-sidebar`) & Toasts (`fabric-toast`) | **`I-13`** (Rang 7) | `I-14`, `I-26` *(nur Teil `mods/fabric-toast/main.js`)* | `mods/fabric-sidebar/main.js`<br>`mods/fabric-sidebar/model.js`<br>`mods/fabric-sidebar/test/model.test.mjs`<br>`mods/fabric-toast/main.js` | **100 % konfliktfrei parallelisierbar** zu B-1, B-2, B-3 und B-4 (keine einzige gemeinsame Datei mit `mods/fabric/`, da die `main.js:1282`-Ergänzung von `I-26` in Bündel 3 liegt). |

**Empfohlene Reihenfolge bei der Verteilung:**
1. **Parallel starten:** **Bündel 5** (`mods/fabric-sidebar/*`, `mods/fabric-toast/main.js`) und **Bündel 1** (`Fabrics`-Absturz `I-01`, Fabric-Filter `I-03`, `fabrics.js`, `repos.js`, `dialogs.js`, `settings.js`) haben **null gemeinsame Dateien** und können sofort gleichzeitig verteilt werden.
2. **Danach in `mods/fabric`:** **Bündel 2** (`stats.js`, `workflows.js`, `pipelines.js`), **Bündel 3** (`inbox.js`, `commands.js`, `main.js:1282`) und **Bündel 4** (`tickets-page.js`, `ticket.js`, `board.js`, `team.js`). Da Bündel 2, 3 und 4 alle in `mods/fabric/main.js`, `mods/fabric/model.js` und `mods/fabric/test/model.test.mjs` eingreifen, sollten sie nacheinander (oder Bündel 2 ohne `main.js`-Änderung parallel) laufen.

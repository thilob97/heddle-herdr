// Nur für die Videoaufnahme: liest Befehle aus `video-command.txt` im
// temporären HERDR_APP_HOME und ruft dieselben Methoden wie die sichtbaren
// Knöpfe auf. Wird ausschließlich in die Kopie unter /tmp eingehängt, nie in
// eine echte Installation.

import { appHome, exec } from "herdr";

export function startVideoDriver(app, cx) {
  const path = `${appHome()}/video-command.txt`;
  let last = "";
  let reading = false;

  cx.timer.every(120, (cx) => {
    if (reading) return;
    reading = true;
    cx.spawn(async () => {
      try {
        const result = await exec("/bin/cat", [path], { timeout: 1000 });
        if (result?.code === 0) {
          const text = String(result.stdout ?? "").trim();
          const cut = text.indexOf("\t");
          const seq = cut >= 0 ? text.slice(0, cut) : "";
          const line = cut >= 0 ? text.slice(cut + 1).trim() : text;
          if (seq && seq !== last && line) {
            last = seq;
            await run(app, line, cx);
          }
        }
      } catch {
        // Noch keine Datei: der nächste Takt liest erneut.
      }
      reading = false;
    });
  });
}

async function run(app, line, cx) {
  const [command, ...rest] = line.split(/\s+/);
  const arg = line.slice(command.length).trim();
  const ctx = app.lastCx ?? cx;
  try {
    switch (command) {
      case "route": {
        const [page, id] = rest;
        app.navigate(page, page === "ticket" && id ? { id } : {}, ctx);
        break;
      }
      case "changes":
        await app.toggleChanges(ctx);
        break;
      case "changes-close":
        app.changesOpen = false;
        break;
      case "accept":
        await app.openAcceptModal(ctx);
        break;
      case "modal-close":
        app.modal = null;
        break;
      case "new":
        app.openNewTicket(ctx);
        app.newWake = false;
        break;
      case "new-repo":
        app.newRepo = arg;
        break;
      case "new-title":
        app.newSentence?.set_value(arg);
        break;
      case "new-create":
        await app.createTicket(ctx);
        break;
      case "comment-draft":
        app.commentInput.set_value(arg);
        break;
      case "comment-send":
        await app.comment(ctx);
        break;
      case "refresh":
        await app.refresh(ctx);
        break;
      case "inbox-filter":
        app.inboxFilter = arg || "all";
        break;
      default:
        break;
    }
  } catch {
    // Eine fehlgeschlagene Aktion soll die Aufnahme nicht abbrechen.
  }
  app.notifyNow?.();
}

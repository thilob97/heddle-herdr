// Wo `heddle` liegt und wo es seine Datenbank ablegt. Vorher stand hier fest
// `${home()}/.local/bin/heddle`; das stimmt nur für den Installer. Brew
// (`/opt/homebrew/bin`), `/usr/local/bin`, `/usr/bin` und ein eigener Pfad in
// `HEDDLE_BIN` werden genauso gefunden. Den Datenordner nennt das CLI selbst
// (`heddle config show --json`), damit `HEDDLE_HOME` und `config.toml` gelten.
// Reine Teile bleiben ohne "herdr"-Import testbar.

/** Pfad ohne abschließende Schrägstriche. */
export function trimSlash(value) {
  return String(value ?? "").replace(/\/+$/, "");
}

/** Installationspfad des Installers: `<Home>/.local/bin/heddle`. */
export function defaultHeddleBinary(home) {
  return `${trimSlash(home)}/.local/bin/heddle`;
}

/** Standard-Datenordner des CLI: `<Home>/.local/share/heddle`. */
export function defaultHeddleHome(home) {
  return `${trimSlash(home)}/.local/share/heddle`;
}

/** Suchreihenfolge: eigener Pfad, Installer, Homebrew, /usr/local, /usr/bin, PATH.
 *  Unter Windows legt der Installer `heddle.exe` unter
 *  `%LOCALAPPDATA%\\Programs\\heddle` ab; `%LOCALAPPDATA%` ist
 *  `<Home>/AppData/Local`, weil die Mod-Sandbox keine Umgebungsvariablen sieht. */
export function heddleCandidates({ home, override = "", platform = "" } = {}) {
  const custom = String(override ?? "").trim();
  const local = `${trimSlash(home)}/AppData/Local`;
  const list = platform === "windows"
    ? [custom, `${local}/Programs/heddle/heddle.exe`, "heddle"]
    : [
      custom,
      `${trimSlash(home)}/.local/bin/heddle`,
      "/opt/homebrew/bin/heddle",
      "/usr/local/bin/heddle",
      "/usr/bin/heddle",
      "heddle",
    ];
  const seen = new Set();
  return list.filter((candidate) => {
    if (!candidate || seen.has(candidate)) return false;
    seen.add(candidate);
    return true;
  });
}

/** `heddle config show --json`: der wirksame `home`-Wert oder null. */
export function parseHeddleHome(stdout) {
  let data;
  try {
    data = JSON.parse(String(stdout ?? ""));
  } catch {
    return null;
  }
  const values = Array.isArray(data?.values) ? data.values : [];
  const row = values.find((entry) => entry?.key === "home");
  const home = String(row?.value ?? "").trim();
  return home || null;
}

/**
 * Erster Kandidat, der `config show --json` beantwortet, gewinnt. `probe(binary)`
 * liefert das Exec-Ergebnis (Code, stdout); Fehler gelten als „nicht gefunden“.
 * Findet sich keiner, bleiben die Installer-Pfade stehen, damit die Oberfläche
 * den echten Fehler zeigt statt still nichts zu tun.
 */
export async function resolveHeddle({ home, override = "", platform = "", probe }) {
  const custom = String(override ?? "").trim();
  for (const binary of heddleCandidates({ home, override: custom, platform })) {
    let result = null;
    try {
      result = await probe(binary);
    } catch {
      result = null;
    }
    if (Number(result?.code ?? 1) !== 0) continue;
    return {
      binary,
      home: parseHeddleHome(result?.stdout) ?? defaultHeddleHome(home),
      source: binary === custom ? "override" : "found",
    };
  }
  return { binary: defaultHeddleBinary(home), home: defaultHeddleHome(home), source: "missing" };
}

/**
 * `HEDDLE_BIN` aus der echten Umgebung. Die Mod-Sandbox hat kein `process.env`;
 * `exec` startet dagegen mit der Umgebung des Menschen. Leer heißt „nicht gesetzt“.
 * Windows kennt `/bin/sh` nicht, dort liest `cmd.exe` die Variable.
 */
export async function heddleBinFromEnv(exec, platform = "") {
  try {
    const result = platform === "windows"
      ? await exec("cmd.exe", ["/d", "/c", "echo %HEDDLE_BIN%"], { timeout: 5000 })
      : await exec("/bin/sh", ["-c", 'printf %s "${HEDDLE_BIN-}"'], { timeout: 5000 });
    if (Number(result?.code ?? 1) !== 0) return "";
    const value = String(result?.stdout ?? "").trim();
    // cmd echo gibt die ungesetzte Variable wörtlich aus.
    return value === "%HEDDLE_BIN%" ? "" : value;
  } catch {
    return "";
  }
}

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

/** Suchreihenfolge: eigener Pfad, Installer, Homebrew, /usr/local, /usr/bin, PATH. */
export function heddleCandidates({ home, override = "" } = {}) {
  const custom = String(override ?? "").trim();
  const seen = new Set();
  return [
    custom,
    `${trimSlash(home)}/.local/bin/heddle`,
    "/opt/homebrew/bin/heddle",
    "/usr/local/bin/heddle",
    "/usr/bin/heddle",
    "heddle",
  ].filter((candidate) => {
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
export async function resolveHeddle({ home, override = "", probe }) {
  const custom = String(override ?? "").trim();
  for (const binary of heddleCandidates({ home, override: custom })) {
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
 */
export async function heddleBinFromEnv(exec) {
  try {
    const result = await exec("/bin/sh", ["-c", 'printf %s "${HEDDLE_BIN-}"'], { timeout: 5000 });
    return Number(result?.code ?? 1) === 0 ? String(result?.stdout ?? "").trim() : "";
  } catch {
    return "";
  }
}

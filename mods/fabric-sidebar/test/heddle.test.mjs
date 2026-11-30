// Tests der heddle-Suche: Kandidatenreihenfolge, config-Auswertung, Fallback.
//   node --test mods/fabric-sidebar/test/*.test.mjs

import test from "node:test";
import assert from "node:assert/strict";

import {
  defaultHeddleBinary, defaultHeddleHome, heddleBinFromEnv, heddleCandidates,
  parseHeddleHome, resolveHeddle, trimSlash,
} from "../heddle.js";

test("Standardpfade folgen dem Installer", () => {
  assert.equal(defaultHeddleBinary("/Users/x"), "/Users/x/.local/bin/heddle");
  assert.equal(defaultHeddleHome("/Users/x/"), "/Users/x/.local/share/heddle");
  assert.equal(trimSlash("/a/b///"), "/a/b");
  assert.equal(trimSlash(""), "");
});

test("Kandidaten: HEDDLE_BIN zuerst, dann Installer, Brew, /usr/local, /usr/bin, PATH", () => {
  assert.deepEqual(heddleCandidates({ home: "/Users/x" }), [
    "/Users/x/.local/bin/heddle",
    "/opt/homebrew/bin/heddle",
    "/usr/local/bin/heddle",
    "/usr/bin/heddle",
    "heddle",
  ]);
  assert.deepEqual(
    heddleCandidates({ home: "/Users/x", override: "/opt/custom/heddle" }).slice(0, 2),
    ["/opt/custom/heddle", "/Users/x/.local/bin/heddle"],
  );
  // Derselbe Pfad doppelt (Override = Installer) bleibt einmal.
  assert.equal(
    heddleCandidates({ home: "/Users/x", override: "/Users/x/.local/bin/heddle" })
      .filter((entry) => entry === "/Users/x/.local/bin/heddle").length,
    1,
  );
});

test("Windows: Installer-Pfad unter %LOCALAPPDATA%, dann PATH", () => {
  assert.deepEqual(heddleCandidates({ home: "C:/Users/x", platform: "windows" }), [
    "C:/Users/x/AppData/Local/Programs/heddle/heddle.exe",
    "heddle",
  ]);
});

test("Windows: resolveHeddle nimmt heddle.exe, wenn es antwortet", async () => {
  const found = await resolveHeddle({
    home: "C:/Users/x",
    platform: "windows",
    probe: async (binary) => (binary.endsWith("heddle.exe") ? config("C:/Users/x/AppData/Local/heddle") : { code: 1 }),
  });
  assert.equal(found.binary, "C:/Users/x/AppData/Local/Programs/heddle/heddle.exe");
  assert.equal(found.home, "C:/Users/x/AppData/Local/heddle");
});

test("config show --json liefert den wirksamen Datenordner", () => {
  const output = JSON.stringify({
    path: "/Users/x/.config/heddle/config.toml",
    datei: true,
    values: [
      { key: "home", env: "HEDDLE_HOME", value: "/tmp/heddle-data", source: "env" },
      { key: "lock_timeout", env: "HEDDLE_LOCK_TIMEOUT", value: "30", source: "standard" },
    ],
  });
  assert.equal(parseHeddleHome(output), "/tmp/heddle-data");
  assert.equal(parseHeddleHome(JSON.stringify({ values: [] })), null);
  assert.equal(parseHeddleHome("kein json"), null);
  assert.equal(parseHeddleHome(""), null);
});

function config(home) {
  return { code: 0, stdout: JSON.stringify({ values: home ? [{ key: "home", value: home }] : [] }), stderr: "" };
}

test("resolveHeddle nimmt den ersten Kandidaten, der antwortet", async () => {
  const seen = [];
  const found = await resolveHeddle({
    home: "/Users/x",
    probe: async (binary) => {
      seen.push(binary);
      if (binary !== "/opt/homebrew/bin/heddle") return { code: 127, stdout: "", stderr: "not found" };
      return config("/tmp/heddle-home");
    },
  });
  assert.deepEqual(seen, ["/Users/x/.local/bin/heddle", "/opt/homebrew/bin/heddle"]);
  assert.deepEqual(found, { binary: "/opt/homebrew/bin/heddle", home: "/tmp/heddle-home", source: "found" });
});

test("resolveHeddle nutzt den Override und meldet die Quelle", async () => {
  const found = await resolveHeddle({
    home: "/Users/x",
    override: "/opt/custom/heddle",
    probe: async (binary) => (binary === "/opt/custom/heddle" ? config("") : { code: 1 }),
  });
  assert.equal(found.binary, "/opt/custom/heddle");
  assert.equal(found.source, "override");
  assert.equal(found.home, "/Users/x/.local/share/heddle");
});

test("resolveHeddle überspringt Fehler und fällt auf die Installer-Pfade zurück", async () => {
  const seen = [];
  const found = await resolveHeddle({
    home: "/Users/x",
    probe: async (binary) => {
      seen.push(binary);
      if (binary === "heddle") throw new Error("spawn failed");
      return { code: 127, stdout: "", stderr: "not found" };
    },
  });
  assert.equal(seen.at(-1), "heddle");
  assert.deepEqual(found, {
    binary: "/Users/x/.local/bin/heddle",
    home: "/Users/x/.local/share/heddle",
    source: "missing",
  });
});

test("HEDDLE_BIN kommt aus der echten Umgebung über exec", async () => {
  const calls = [];
  const value = await heddleBinFromEnv(async (command, args, options) => {
    calls.push({ command, args, options });
    return { code: 0, stdout: "/opt/custom/heddle\n", stderr: "" };
  });
  assert.equal(value, "/opt/custom/heddle");
  assert.equal(calls[0].command, "/bin/sh");
  assert.match(calls[0].args[1], /HEDDLE_BIN/);
  assert.equal(calls[0].options.timeout, 5000);
});

test("heddleBinFromEnv bleibt leer, wenn die Shell scheitert oder fehlt", async () => {
  assert.equal(await heddleBinFromEnv(async () => ({ code: 1, stdout: "/x", stderr: "" })), "");
  assert.equal(await heddleBinFromEnv(async () => { throw new Error("no sh"); }), "");
});

test("heddleBinFromEnv liest HEDDLE_BIN unter Windows über cmd.exe", async () => {
  const calls = [];
  const value = await heddleBinFromEnv(async (command, args) => {
    calls.push({ command, args });
    return { code: 0, stdout: "C:\\bin\\heddle.exe\r\n", stderr: "" };
  }, "windows");
  assert.equal(value, "C:\\bin\\heddle.exe");
  assert.equal(calls[0].command, "cmd.exe");
  assert.match(calls[0].args.join(" "), /HEDDLE_BIN/);

  // cmd gibt eine ungesetzte Variable wörtlich aus.
  assert.equal(await heddleBinFromEnv(async () => ({ code: 0, stdout: "%HEDDLE_BIN%\r\n" }), "windows"), "");
});

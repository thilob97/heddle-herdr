#!/bin/sh
# Prüft install.sh ohne Herdr und ohne Netz: Link, Kopie, --force, Altmanifest,
# Release-Archiv ohne layouts/ und --uninstall. Läuft in einem temporären
# HERDR_APP_HOME; der echte App-Ordner bleibt unberührt.
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
work=$(mktemp -d 2>/dev/null || mktemp -d -t heddle-herdr-test)
app="${work}/app"
trap 'rm -rf "$work"' EXIT HUP INT TERM

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
run() { HERDR_APP_HOME="$app" sh "${root}/install.sh" --no-verify "$@"; }
manifest="${app}/heddle-herdr-install.txt"

# --link verlinkt Mods und Layout auf den Checkout.
run --link >/dev/null
[ -L "${app}/mods/fabric" ] || fail "mods/fabric ist kein Symlink"
[ -L "${app}/layouts/fabric.json" ] || fail "layouts/fabric.json ist kein Symlink"
[ "$(readlink "${app}/layouts/fabric.json")" = "${root}/layouts/fabric.json" ] ||
  fail "Layout zeigt nicht auf den Checkout"
grep -qxF 'mods/fabric' "$manifest" || fail "Manifest nennt mods/fabric nicht"
grep -qxF 'layouts/fabric.json' "$manifest" || fail "Manifest nennt layouts/fabric.json nicht"

# Erneutes --link ersetzt die eigenen Links ohne --force.
run --link >/dev/null
[ -L "${app}/layouts/fabric.json" ] || fail "erneutes --link hat das Layout verloren"

# Kopiermodus ersetzt die Links durch Dateien.
run --from-dir "$root" >/dev/null
[ -L "${app}/layouts/fabric.json" ] && fail "Layout blieb ein Symlink"
cmp -s "${root}/layouts/fabric.json" "${app}/layouts/fabric.json" ||
  fail "kopiertes Layout weicht ab"
[ -L "${app}/mods/fabric" ] && fail "Mod blieb ein Symlink"
[ -e "${app}/mods/fabric/gpui-kit.d.ts" ] && fail "Editor-Hilfe wurde mitkopiert"

# Fremde Datei braucht --force.
rm -rf "$app"
mkdir -p "${app}/layouts"
printf '{}\n' > "${app}/layouts/fabric.json"
if run --from-dir "$root" >/dev/null 2>&1; then
  fail "fremdes Layout wurde ohne --force ersetzt"
fi
run --from-dir "$root" --force >/dev/null
cmp -s "${root}/layouts/fabric.json" "${app}/layouts/fabric.json" ||
  fail "--force hat das Layout nicht ersetzt"

# Altes Manifest (nur Mod-Namen) bleibt abwärtskompatibel; die alte
# Installation kannte noch keine layouts/.
rm -rf "${app}/layouts"
printf '# alt\nfabric\nfabric-sidebar\nfabric-toast\nagents-filtered\n' > "$manifest"
run --from-dir "$root" >/dev/null
grep -qxF 'layouts/fabric.json' "$manifest" || fail "Upgrade schreibt Layout nicht ins Manifest"
printf 'fabric\n' > "$manifest"
run --uninstall >/dev/null
[ -e "${app}/mods/fabric" ] && fail "--uninstall entfernte fabric nicht"
[ -e "${app}/layouts/fabric.json" ] || fail "--uninstall entfernte fremdes Layout"
[ -e "${app}/mods/fabric-sidebar" ] || fail "--uninstall entfernte nicht gelisteten Mod"

# Altes Release-Archiv ohne layouts/ installiert weiterhin die Mods.
rm -rf "$app"
tar -czf "${work}/old.tar.gz" -C "$root" mods
HERDR_APP_HOME="$app" sh "${root}/install.sh" --no-verify --tarball "${work}/old.tar.gz" >/dev/null
[ -f "${app}/mods/fabric/main.js" ] || fail "Archiv ohne layouts/ installierte keine Mods"
grep -q '^layouts/' "$manifest" && fail "Manifest nennt ein fehlendes Layout"

# --uninstall räumt Mods, Layout und Manifest ab.
run --uninstall >/dev/null
[ -e "${app}/mods/fabric" ] && fail "Mod blieb nach --uninstall"
[ -e "${app}/layouts/fabric.json" ] && fail "Layout blieb nach --uninstall"
[ -f "$manifest" ] && fail "Manifest blieb nach --uninstall"

printf 'ok\n'

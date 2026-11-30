#!/bin/sh
# Installiert die heddle-Mods und -Layouts in Herdrs App-Ordner:
#   ${HERDR_APP_HOME:-~/.config/herdr-app}/mods/<name>
#   ${HERDR_APP_HOME:-~/.config/herdr-app}/layouts/<name>.json
#
#   ./install.sh                     neuestes Release laden und kopieren
#   ./install.sh --version v1.2.3    bestimmtes Release
#   ./install.sh --from-dir .        aus diesem Checkout kopieren
#   ./install.sh --link              Checkout verlinken (Entwicklung, Hot Reload)
#   ./install.sh --uninstall         die zuletzt installierten Mods/Layouts entfernen
#
# Herdr lädt `mods/<name>/` live nach; `--link` zeigt auf den Checkout, damit
# jede gespeicherte Datei sofort ankommt.
set -eu

REPO="thilob97/heddle-herdr"
MODS="fabric fabric-sidebar fabric-toast agents-filtered"
LAYOUTS="fabric"
ASSET="heddle-herdr-mods.tar.gz"

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
APP_HOME=${HERDR_APP_HOME:-${HOME}/.config/herdr-app}
DEST="${APP_HOME}/mods"
LAYOUT_DEST="${APP_HOME}/layouts"
MANIFEST="${APP_HOME}/heddle-herdr-install.txt"

MODE="download"
SOURCE=""
TARBALL=""
VERSION=""
FORCE=0
UNINSTALL=0
VERIFY=1
TMP=""

say() { printf '%s\n' "$*"; }
die() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }

cleanup() { [ -z "$TMP" ] || rm -rf "$TMP"; }
trap cleanup EXIT HUP INT TERM

usage() {
  sed -n '2,14p' "$0" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
  case "$1" in
    --link) MODE="link" ;;
    --from-dir)
      [ $# -ge 2 ] || die "--from-dir braucht einen Pfad"
      shift
      SOURCE=$1
      [ "$MODE" = "link" ] || MODE="copy"
      ;;
    --tarball)
      [ $# -ge 2 ] || die "--tarball braucht eine Datei"
      shift
      TARBALL=$1
      MODE="tarball"
      ;;
    --version)
      [ $# -ge 2 ] || die "--version braucht z. B. v1.0.0"
      shift
      VERSION=$1
      ;;
    --uninstall) UNINSTALL=1 ;;
    --force) FORCE=1 ;;
    --no-verify) VERIFY=0 ;;
    -h|--help) usage; exit 0 ;;
    *) die "unbekannte Option: $1 (--help)" ;;
  esac
  shift
done

manifest_entries() {
  [ -f "$MANIFEST" ] || return 0
  grep -v '^#' "$MANIFEST" 2>/dev/null | grep -v '^$' || true
}

if [ "$UNINSTALL" -eq 1 ]; then
  entries=$(manifest_entries)
  if [ -z "$entries" ]; then
    entries=""
    for name in $MODS; do entries="$entries mods/$name"; done
    for name in $LAYOUTS; do entries="$entries layouts/${name}.json"; done
  fi
  for entry in $entries; do
    case "$entry" in
      # Neues Format: Pfad relativ zum App-Ordner (mods/..., layouts/...).
      */*) target="${APP_HOME}/${entry}" ;;
      # Altes Manifest: nur der Mod-Name.
      *) target="${DEST}/${entry}" ;;
    esac
    if [ -L "$target" ] || [ -e "$target" ]; then
      rm -rf -- "$target"
      say "entfernt: $target"
    fi
  done
  rm -f -- "$MANIFEST"
  say "Fertig. Herdr lädt die entfernten Mods beim nächsten Start nicht mehr."
  exit 0
fi

managed() {
  [ -f "$MANIFEST" ] || return 1
  if grep -qxF -- "$1" "$MANIFEST"; then return 0; fi
  # Altes Manifest listete Mods ohne "mods/"-Präfix.
  case "$1" in
    mods/*) grep -qxF -- "${1#mods/}" "$MANIFEST" ;;
    *) return 1 ;;
  esac
}

prepare_target() {
  key=$1
  target=$2
  if [ -L "$target" ] || [ -e "$target" ]; then
    if managed "$key" || [ "$FORCE" -eq 1 ]; then
      rm -rf -- "$target"
    else
      die "$target existiert und stammt nicht von diesem Installer. Vorhandenes entfernen oder --force nutzen."
    fi
  fi
}

fetch() {
  url=$1
  out=$2
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL --retry 2 -o "$out" "$url"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -O "$out" "$url"
  else
    die "weder curl noch wget gefunden"
  fi
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

download_release() {
  TMP=$(mktemp -d 2>/dev/null || mktemp -d -t heddle-herdr)
  base="https://github.com/${REPO}/releases"
  if [ -n "$VERSION" ]; then
    base="${base}/download/${VERSION}"
  else
    base="${base}/latest/download"
  fi
  say "Lade ${base}/${ASSET}"
  fetch "${base}/${ASSET}" "${TMP}/${ASSET}"
  fetch "${base}/SHA256SUMS" "${TMP}/SHA256SUMS"
  expected=$(awk -v name="$ASSET" '$2 == name { print $1 }' "${TMP}/SHA256SUMS")
  [ -n "$expected" ] || die "SHA256SUMS nennt ${ASSET} nicht"
  actual=$(sha256 "${TMP}/${ASSET}")
  [ "$expected" = "$actual" ] || die "Prüfsumme falsch: ${actual} statt ${expected}"
  mkdir -p "${TMP}/aus"
  tar -xzf "${TMP}/${ASSET}" -C "${TMP}/aus"
  [ -d "${TMP}/aus/mods" ] || die "Archiv enthält kein mods/"
  SOURCE="${TMP}/aus"
  MODE="copy"
}

case "$MODE" in
  link)
    SOURCE=${SOURCE:-$SCRIPT_DIR}
    [ -d "$SOURCE/mods" ] || die "$SOURCE/mods fehlt; --link braucht einen Checkout"
    ;;
  copy)
    [ -n "$SOURCE" ] || die "--from-dir braucht einen Checkout"
    [ -d "$SOURCE/mods" ] || die "$SOURCE/mods fehlt"
    ;;
  tarball)
    [ -f "$TARBALL" ] || die "Archiv fehlt: $TARBALL"
    TMP=$(mktemp -d 2>/dev/null || mktemp -d -t heddle-herdr)
    mkdir -p "${TMP}/aus"
    tar -xzf "$TARBALL" -C "${TMP}/aus"
    [ -d "${TMP}/aus/mods" ] || die "Archiv enthält kein mods/"
    SOURCE="${TMP}/aus"
    MODE="copy"
    ;;
  download) download_release ;;
esac

mkdir -p "$DEST"
INSTALLED=""

for name in $MODS; do
  prepare_target "mods/${name}" "${DEST}/${name}"
  if [ "$MODE" = "link" ]; then
    ln -s "$(CDPATH= cd -- "$SOURCE/mods/$name" && pwd)" "${DEST}/${name}"
    say "verlinkt: ${DEST}/${name}"
  else
    cp -R "$SOURCE/mods/$name" "${DEST}/${name}"
    # Vom Herdr-Start erzeugte Editor-Hilfen gehören nicht in eine Installation.
    rm -f "${DEST}/${name}/gpui-kit.d.ts" "${DEST}/${name}/herdr.d.ts" "${DEST}/${name}/jsconfig.json"
    say "kopiert: ${DEST}/${name}"
  fi
  INSTALLED="${INSTALLED} mods/${name}"
done

for name in $LAYOUTS; do
  src="${SOURCE}/layouts/${name}.json"
  if [ ! -f "$src" ]; then
    # Alte Releases kennen noch keine Layouts.
    say "übersprungen: layouts/${name}.json ist im Paket nicht enthalten"
    continue
  fi
  mkdir -p "$LAYOUT_DEST"
  prepare_target "layouts/${name}.json" "${LAYOUT_DEST}/${name}.json"
  if [ "$MODE" = "link" ]; then
    ln -s "$(CDPATH= cd -- "${SOURCE}/layouts" && pwd)/${name}.json" "${LAYOUT_DEST}/${name}.json"
    say "verlinkt: ${LAYOUT_DEST}/${name}.json"
  else
    cp "$src" "${LAYOUT_DEST}/${name}.json"
    say "kopiert: ${LAYOUT_DEST}/${name}.json"
  fi
  INSTALLED="${INSTALLED} layouts/${name}.json"
done

{
  printf '# Von heddle-herdr installiert (%s)\n' "$MODE"
  for entry in $INSTALLED; do printf '%s\n' "$entry"; done
} > "$MANIFEST"

if [ "$VERIFY" -eq 1 ] && command -v herdr-app >/dev/null 2>&1; then
  for name in $MODS; do
    herdr-app check "${DEST}/${name}" || die "herdr-app check ${name} fehlgeschlagen"
  done
fi

say "Fertig. Herdr lädt die Mods aus ${DEST} und die Layouts aus ${LAYOUT_DEST}."

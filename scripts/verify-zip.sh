#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <zip-file>" >&2
    exit 1
fi

ZIP="$1"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

need_cmd() {
    command -v "$1" >/dev/null 2>&1 || { echo "ERROR: missing $1" >&2; exit 1; }
}

need_cmd unzip
need_cmd jq
need_cmd glib-compile-schemas

echo "==> Verify zip: $(basename "$ZIP")"
unzip -q "$ZIP" -d "$TMP_DIR"

for file in metadata.json extension.js prefs.js stylesheet.css; do
    [[ -f "$TMP_DIR/$file" ]] || { echo "ERROR: missing $file in package" >&2; exit 1; }
done

for icon in cpu download gpu ram swap upload; do
    [[ -f "$TMP_DIR/icons/${icon}-symbolic.svg" ]] || {
        echo "ERROR: missing icons/${icon}-symbolic.svg in package" >&2
        exit 1
    }
done

[[ -f "$TMP_DIR/schemas/org.gnome.shell.extensions.sysmonitor.gschema.xml" ]] || {
    echo "ERROR: missing gschema in package" >&2
    exit 1
}

DOMAIN="$(jq -r '."gettext-domain" // .uuid' "$TMP_DIR/metadata.json")"
[[ -f "$TMP_DIR/locale/es/LC_MESSAGES/${DOMAIN}.mo" ]] || {
    echo "ERROR: missing Spanish translation (${DOMAIN}.mo) in package" >&2
    exit 1
}

glib-compile-schemas --strict --dry-run "$TMP_DIR/schemas"

if [[ -f "$TMP_DIR/extensionLegacy.js" || -f "$TMP_DIR/prefsLegacy.js" ]]; then
    echo "ERROR: legacy implementation found in package" >&2
    exit 1
fi

if ! cmp -s "$ROOT_DIR/stylesheet.css" "$TMP_DIR/stylesheet.css"; then
    echo "ERROR: stylesheet.css in package differs from source" >&2
    exit 1
fi

if [[ -d "$ROOT_DIR/venv/bin" ]] && [[ -x "$ROOT_DIR/venv/bin/shexli" ]]; then
    echo "==> shexli"
    "$ROOT_DIR/venv/bin/shexli" "$ZIP"
fi

VERSION="$(jq -r '.version' "$TMP_DIR/metadata.json")"
SHELL_RANGE="$(jq -r '."shell-version" | join(", ")' "$TMP_DIR/metadata.json")"
echo "    OK: v${VERSION} | GNOME ${SHELL_RANGE}"

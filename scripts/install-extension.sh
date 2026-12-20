#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UUID="$(jq -r '.uuid' "${ROOT_DIR}/metadata.json")"
ZIP="${ROOT_DIR}/dist/${UUID}.shell-extension.zip"
EXT_DIR="$HOME/.local/share/gnome-shell/extensions/${UUID}"

for command in glib-compile-schemas gnome-extensions unzip; do
    if ! command -v "${command}" >/dev/null 2>&1; then
        echo "ERROR: required command not found: ${command}" >&2
        exit 1
    fi
done

if [[ ! -f "${ZIP}" ]]; then
    echo "ERROR: extension ZIP not found: ${ZIP}" >&2
    echo "Run: make pack-zip" >&2
    exit 1
fi

gnome-extensions disable "${UUID}" 2>/dev/null || true
rm -rf "${EXT_DIR}"
mkdir -p "${EXT_DIR}"
unzip -q "${ZIP}" -d "${EXT_DIR}"
glib-compile-schemas "${EXT_DIR}/schemas/"

GLOBAL_SCHEMAS="$HOME/.local/share/glib-2.0/schemas"
mkdir -p "${GLOBAL_SCHEMAS}"
cp "${EXT_DIR}/schemas/"*.gschema.xml "${GLOBAL_SCHEMAS}/"
glib-compile-schemas "${GLOBAL_SCHEMAS}"

if ! gnome-extensions enable "${UUID}"; then
    echo "ERROR: files were installed, but the extension could not be enabled." >&2
    echo "Run 'gnome-extensions enable ${UUID}' from an active GNOME session." >&2
    exit 1
fi

echo "==> Installed ${UUID}"

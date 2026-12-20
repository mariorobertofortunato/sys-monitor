#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${1:-${ROOT_DIR}/dist}"

need_cmd() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "ERROR: required command not found: $1" >&2
        exit 1
    fi
}

need_cmd jq
need_cmd gnome-extensions
need_cmd bash

UUID="$(jq -r '.uuid' "${ROOT_DIR}/metadata.json")"
DOMAIN="$(jq -r '."gettext-domain" // .uuid' "${ROOT_DIR}/metadata.json")"
mkdir -p "${OUT_DIR}"

bash "${ROOT_DIR}/scripts/build-locale.sh"
gnome-extensions pack "${ROOT_DIR}" \
    --force \
    --out-dir "${OUT_DIR}" \
    --podir="${ROOT_DIR}/po" \
    --gettext-domain="${DOMAIN}" \
    --extra-source=icons

ZIP="${OUT_DIR}/${UUID}.shell-extension.zip"
if [[ ! -f "${ZIP}" ]]; then
    echo "ERROR: expected pack output not found: ${ZIP}" >&2
    exit 1
fi

bash "${ROOT_DIR}/scripts/verify-zip.sh" "${ZIP}"
echo "==> Created ${ZIP}"

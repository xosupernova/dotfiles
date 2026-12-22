#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="${SCRIPT_DIR}/themes/catppuccin-mocha"
THEME_DST="/usr/share/plymouth/themes/catppuccin-mocha"
SUDO="sudo"
if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    SUDO=""
fi

if [[ ! -d "$THEME_SRC" ]]; then
    echo "[ERROR] Plymouth theme source not found: $THEME_SRC" >&2
    exit 1
fi

echo "[INFO] Installing Catppuccin Mocha Plymouth theme to ${THEME_DST}..."
$SUDO mkdir -p /usr/share/plymouth/themes
$SUDO rm -rf "$THEME_DST"
$SUDO cp -r "$THEME_SRC" "$THEME_DST"

echo "[INFO] Setting catppuccin-mocha as default Plymouth theme and rebuilding initramfs..."
$SUDO plymouth-set-default-theme -R catppuccin-mocha
echo "[OK] Catppuccin Mocha Plymouth boot splash installed."

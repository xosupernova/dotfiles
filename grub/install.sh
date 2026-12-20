#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SRC="${SCRIPT_DIR}/themes/catppuccin-mocha"
THEME_DST="/usr/share/grub/themes/catppuccin-mocha"
GRUB_CFG="/etc/default/grub"

if [[ ! -d "$THEME_SRC" ]]; then
    echo "[ERROR] GRUB theme source not found: $THEME_SRC" >&2
    exit 1
fi

echo "[INFO] Installing Catppuccin Mocha GRUB theme to $THEME_DST..."
sudo mkdir -p /usr/share/grub/themes
sudo rm -rf "$THEME_DST"
sudo cp -r "$THEME_SRC" "$THEME_DST"

if grep -q '^GRUB_THEME=' "$GRUB_CFG"; then
    sudo sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"${THEME_DST}/theme.txt\"|" "$GRUB_CFG"
elif grep -q '^#GRUB_THEME=' "$GRUB_CFG"; then
    sudo sed -i "s|^#GRUB_THEME=.*|GRUB_THEME=\"${THEME_DST}/theme.txt\"|" "$GRUB_CFG"
else
    echo "GRUB_THEME=\"${THEME_DST}/theme.txt\"" | sudo tee -a "$GRUB_CFG" >/dev/null
fi

echo "[INFO] Regenerating /boot/grub/grub.cfg..."
sudo grub-mkconfig -o /boot/grub/grub.cfg
echo "[OK] Catppuccin Mocha GRUB theme installed."

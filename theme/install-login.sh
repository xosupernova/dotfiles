#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOGIN_CFG="/var/lib/plasmalogin/.config"
SUDO="sudo"
if [[ "${EUID:-$(id -u)}" -eq 0 ]]; then
    SUDO=""
fi

echo "[INFO] Installing Catppuccin Mocha Plasma theme, color schemes, and cursors system-wide..."
$SUDO mkdir -p \
    /usr/share/plasma/desktoptheme \
    /usr/share/plasma/look-and-feel \
    /usr/share/color-schemes \
    /usr/share/icons

$SUDO rm -rf /usr/share/plasma/desktoptheme/n0va-glass
$SUDO cp -r "${SCRIPT_DIR}/desktoptheme/n0va-glass" /usr/share/plasma/desktoptheme/n0va-glass

for lnf in dev.n0va.glass Catppuccin-Mocha-Blue; do
    if [[ -d "${SCRIPT_DIR}/look-and-feel/${lnf}" ]]; then
        $SUDO rm -rf "/usr/share/plasma/look-and-feel/${lnf}"
        $SUDO cp -r "${SCRIPT_DIR}/look-and-feel/${lnf}" "/usr/share/plasma/look-and-feel/${lnf}"
    fi
done

$SUDO cp "${SCRIPT_DIR}/color-schemes/N0vaGlassDark.colors" /usr/share/color-schemes/
if [[ -f "${SCRIPT_DIR}/color-schemes/CatppuccinMochaBlue.colors" ]]; then
    $SUDO cp "${SCRIPT_DIR}/color-schemes/CatppuccinMochaBlue.colors" /usr/share/color-schemes/
fi

for cur in catppuccin-mocha-blue-cursors catppuccin-mocha-dark-cursors; do
    if [[ -d "${HOME}/.local/share/icons/${cur}" ]]; then
        $SUDO rm -rf "/usr/share/icons/${cur}"
        $SUDO cp -r "${HOME}/.local/share/icons/${cur}" "/usr/share/icons/${cur}"
    fi
done

if [[ -d "${SCRIPT_DIR}/wallpapers" ]]; then
    echo "[INFO] Installing Catppuccin Mocha wallpapers to /usr/share/wallpapers/catppuccin-mocha..."
    $SUDO mkdir -p /usr/share/wallpapers/catppuccin-mocha
    $SUDO cp -r "${SCRIPT_DIR}/wallpapers/"* /usr/share/wallpapers/catppuccin-mocha/
fi

DEFAULT_WP="/usr/share/wallpapers/catppuccin-mocha/wavy_lines_v01_5120x2880.png"
if [[ -f "$DEFAULT_WP" ]]; then
    echo "[INFO] Setting login screen wallpaper in /etc/plasmalogin.conf..."
    $SUDO python3 - "$DEFAULT_WP" <<'PY'
import pathlib, sys
wp = sys.argv[1]
p = pathlib.Path("/etc/plasmalogin.conf")
text = p.read_text() if p.exists() else "[Autologin]\nSession=plasma\n"
lines = [l for l in text.splitlines() if not l.startswith("WallpaperPluginId=") and not l.startswith("Image=")]
out = []
skip_wp_section = False
for l in lines:
    if l.strip() == "[Greeter]":
        skip_wp_section = False
        continue
    if l.strip().startswith("[Greeter][Wallpaper]"):
        skip_wp_section = True
        continue
    if l.strip().startswith("[") and skip_wp_section:
        skip_wp_section = False
    if not skip_wp_section:
        out.append(l)
body = "\n".join(out).strip() + "\n\n"
body += "[Greeter]\nWallpaperPluginId=org.kde.image\n\n"
body += f"[Greeter][Wallpaper][org.kde.image][General]\nImage=file://{wp}\n"
p.write_text(body)
PY
fi

if $SUDO test -d "$LOGIN_CFG"; then
    echo "[INFO] Applying Catppuccin Mocha colors & n0va-glass style to plasma-login-manager..."
    $SUDO install -o plasmalogin -g plasmalogin -m 600 \
        "${SCRIPT_DIR}/color-schemes/N0vaGlassDark.colors" \
        "${LOGIN_CFG}/kdeglobals"

    # Append LookAndFeelPackage + contrast settings for greeter
    $SUDO tee -a "${LOGIN_CFG}/kdeglobals" >/dev/null <<'EOF'

[KDE]
LookAndFeelPackage=Catppuccin-Mocha-Blue
contrast=4
frameContrast=0.2
EOF
    $SUDO chown plasmalogin:plasmalogin "${LOGIN_CFG}/kdeglobals"

    # Set n0va-glass Plasma Style for the greeter
    $SUDO tee "${LOGIN_CFG}/plasmarc" >/dev/null <<'EOF'
[Theme]
name=n0va-glass

[Wallpapers]
usersWallpapers=
EOF
    $SUDO chown plasmalogin:plasmalogin "${LOGIN_CFG}/plasmarc"
    $SUDO chmod 600 "${LOGIN_CFG}/plasmarc"

    # Ensure Catppuccin Mocha cursor is active on the greeter
    $SUDO tee "${LOGIN_CFG}/kcminputrc" >/dev/null <<'EOF'
[Mouse]
cursorTheme=catppuccin-mocha-blue-cursors
EOF
    $SUDO chown plasmalogin:plasmalogin "${LOGIN_CFG}/kcminputrc"
    $SUDO chmod 644 "${LOGIN_CFG}/kcminputrc"

    # Sync monitor layout & primary screen priority (3440x1440 primary, wallpaper on both)
    if [[ -f "${HOME}/.config/kwinoutputconfig.json" ]]; then
        echo "[INFO] Syncing display layout & primary monitor priority to plasma-login-manager..."
        $SUDO install -o plasmalogin -g plasmalogin -m 644 \
            "${HOME}/.config/kwinoutputconfig.json" \
            "${LOGIN_CFG}/kwinoutputconfig.json"
    fi
fi

echo "[OK] Catppuccin Mocha login screen theme installed for plasma-login-manager."

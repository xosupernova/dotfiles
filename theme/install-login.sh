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

apply_greeter_plasma_config() {
    local cfg_dir="$1"
    local user_grp="$2"
    local label="$3"

    echo "[INFO] Applying Catppuccin Mocha colors & n0va-glass style to ${label}..."
    $SUDO mkdir -p "$cfg_dir"
    $SUDO chown "$user_grp" "$cfg_dir"

    $SUDO install -o "${user_grp%%:*}" -g "${user_grp##*:}" -m 600 \
        "${SCRIPT_DIR}/color-schemes/N0vaGlassDark.colors" \
        "${cfg_dir}/kdeglobals"

    # Append LookAndFeelPackage + contrast settings for greeter
    $SUDO tee -a "${cfg_dir}/kdeglobals" >/dev/null <<'EOF'

[KDE]
LookAndFeelPackage=Catppuccin-Mocha-Blue
contrast=4
frameContrast=0.2
EOF
    $SUDO chown "$user_grp" "${cfg_dir}/kdeglobals"

    # Set n0va-glass Plasma Style for the greeter
    $SUDO tee "${cfg_dir}/plasmarc" >/dev/null <<'EOF'
[Theme]
name=n0va-glass

[Wallpapers]
usersWallpapers=
EOF
    $SUDO chown "$user_grp" "${cfg_dir}/plasmarc"
    $SUDO chmod 600 "${cfg_dir}/plasmarc"

    # Ensure Catppuccin Mocha cursor is active on the greeter
    $SUDO tee "${cfg_dir}/kcminputrc" >/dev/null <<'EOF'
[Mouse]
cursorTheme=catppuccin-mocha-blue-cursors
EOF
    $SUDO chown "$user_grp" "${cfg_dir}/kcminputrc"
    $SUDO chmod 644 "${cfg_dir}/kcminputrc"

    # Sync monitor layout & primary screen priority (3440x1440 primary, wallpaper on both)
    if [[ -f "${HOME}/.config/kwinoutputconfig.json" ]]; then
        echo "[INFO] Syncing display layout & primary monitor priority to ${label}..."
        $SUDO install -o "${user_grp%%:*}" -g "${user_grp##*:}" -m 644 \
            "${HOME}/.config/kwinoutputconfig.json" \
            "${cfg_dir}/kwinoutputconfig.json"
    fi
}

# 1. Configure SDDM if installed
if command -v sddm >/dev/null 2>&1 || [[ -d /usr/share/sddm/themes/breeze ]]; then
    echo "[INFO] Configuring SDDM with Catppuccin Mocha theme, wallpaper, and cursors..."
    $SUDO mkdir -p /etc/sddm.conf.d
    $SUDO tee /etc/sddm.conf.d/10-catppuccin-mocha.conf >/dev/null <<'EOF'
[Theme]
Current=breeze
CursorTheme=catppuccin-mocha-blue-cursors
EOF

    if [[ -d /usr/share/sddm/themes/breeze && -f "$DEFAULT_WP" ]]; then
        $SUDO tee /usr/share/sddm/themes/breeze/theme.conf.user >/dev/null <<EOF
[General]
type=image
color=#1e1e2e
background=${DEFAULT_WP}
EOF
    fi

    if id -u sddm >/dev/null 2>&1; then
        apply_greeter_plasma_config "/var/lib/sddm/.config" "sddm:sddm" "SDDM"
    fi
fi

# 2. Configure plasma-login-manager if installed
if $SUDO test -d "$LOGIN_CFG" || id -u plasmalogin >/dev/null 2>&1; then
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

    apply_greeter_plasma_config "$LOGIN_CFG" "plasmalogin:plasmalogin" "plasma-login-manager"
fi

echo "[OK] Catppuccin Mocha login screen theme installed."

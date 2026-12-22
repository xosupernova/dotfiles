#!/usr/bin/env sh
set -eu

# ==============================================================================
# n0va-glass KDE Plasma 6 Theme Suite Installer
# Installs Plasma Style, Global Theme, Aurorae Window Decoration & Color Scheme
# ==============================================================================

ESC=$(printf '\033')
GREEN="${ESC}[0;32m"
BLUE="${ESC}[0;34m"
YELLOW="${ESC}[0;33m"
RED="${ESC}[0;31m"
NC="${ESC}[0m"

info()    { printf '%s[INFO]%s %s\n' "$BLUE" "$NC" "$1"; }
success() { printf '%s[OK]%s %s\n' "$GREEN" "$NC" "$1"; }
warn()    { printf '%s[WARN]%s %s\n' "$YELLOW" "$NC" "$1"; }
err()     { printf '%s[ERROR]%s %s\n' "$RED" "$NC" "$1" >&2; }

THEME_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

PLASMA_DATA_DIR="$XDG_DATA_HOME/plasma"
DESKTOPTHEME_DST="$PLASMA_DATA_DIR/desktoptheme/n0va-glass"
LOOKANDFEEL_DST="$PLASMA_DATA_DIR/look-and-feel/dev.n0va.glass"
CATPPUCCIN_LNF_DST="$PLASMA_DATA_DIR/look-and-feel/Catppuccin-Mocha-Blue"
AURORAE_DST="$XDG_DATA_HOME/aurorae/themes/n0va-glass"
COLORSCHEME_DST="$XDG_DATA_HOME/color-schemes/N0vaGlassDark.colors"
START_ICON_DST="$XDG_DATA_HOME/icons/cachyos-mocha.svg"
START_ICON_HICOLOR_DST="$XDG_DATA_HOME/icons/hicolor/scalable/apps/cachyos-mocha.svg"

DESKTOPTHEME_SRC="$THEME_DIR/desktoptheme/n0va-glass"
LOOKANDFEEL_SRC="$THEME_DIR/look-and-feel/dev.n0va.glass"
CATPPUCCIN_LNF_SRC="$THEME_DIR/look-and-feel/Catppuccin-Mocha-Blue"
AURORAE_SRC="$THEME_DIR/aurorae/n0va-glass"
COLORSCHEME_SRC="$THEME_DIR/color-schemes/N0vaGlassDark.colors"
START_ICON_SRC="$THEME_DIR/icons/cachyos-mocha.svg"

MODE="symlink"
APPLY_MODE="none"
RELOAD_PLASMA=1
USE_AURORAE=0

usage() {
    cat <<'EOF'
Usage: ./theme/install.sh [OPTIONS]

Options:
  --copy           Copy theme packages instead of symlinking
  --apply          Apply Plasma Style, N0vaGlassDark color scheme, and native Breeze window deco
  --apply-global   Apply the full dev.n0va.glass Global Theme (including panel layout)
  --aurorae        Also apply the custom n0va-glass Aurorae window decoration (optional)
  --no-reload      Install files without reloading plasmashell
  -h, --help       Show this help message
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --copy)
            MODE="copy"
            ;;
        --apply)
            APPLY_MODE="style"
            ;;
        --apply-global)
            APPLY_MODE="global"
            ;;
        --aurorae)
            USE_AURORAE=1
            ;;
        --no-reload)
            RELOAD_PLASMA=0
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            err "Unknown option: $1"
            usage
            exit 1
            ;;
    esac
    shift
done

install_entry() {
    src="$1"
    dst="$2"
    label="$3"

    if [ ! -e "$src" ]; then
        err "Missing theme source: $src"
        exit 1
    fi

    mkdir -p "$(dirname "$dst")"

    # Prevent nested symlink inside an existing non-symlink directory
    if [ -L "$dst" ] || [ -e "$dst" ]; then
        rm -rf "$dst"
    fi

    if [ "$MODE" = "copy" ]; then
        cp -R "$src" "$dst"
        success "Copied $label -> $dst"
    else
        ln -snf "$src" "$dst"
        success "Linked $label -> $dst"
    fi
}

clear_plasma_cache() {
    removed=0
    for cache_file in \
        "$XDG_CACHE_HOME"/plasma_theme_n0va-glass*.kcache \
        "$XDG_CACHE_HOME"/plasma-svgelements-n0va-glass* \
        "$XDG_CACHE_HOME"/icon-cache.kcache; do
        if [ -e "$cache_file" ]; then
            rm -f "$cache_file"
            removed=1
        fi
    done

    if [ "$removed" -eq 1 ]; then
        info "Cleared Plasma SVG theme cache for n0va-glass"
    fi
}

apply_window_decoration() {
    apply_cmd=""
    if [ -x /usr/lib/plasma-apply-aurorae ]; then
        apply_cmd="/usr/lib/plasma-apply-aurorae"
    elif command -v kwin-applywindowdecoration >/dev/null 2>&1; then
        apply_cmd="kwin-applywindowdecoration"
    fi

    if [ -n "$apply_cmd" ]; then
        if [ "$USE_AURORAE" -eq 1 ]; then
            info "Applying Aurorae Window Decoration: __aurorae__svg__n0va-glass..."
            "$apply_cmd" Breeze >/dev/null 2>&1 || true
            "$apply_cmd" __aurorae__svg__n0va-glass || true
        else
            info "Applying native Breeze Window Decoration (inherits N0vaGlassDark colors without Wayland flicker)..."
            "$apply_cmd" Breeze || true
        fi
    else
        warn "plasma-apply-aurorae not found; select 'Breeze' in System Settings -> Window Decorations."
    fi

    if [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ] && command -v qdbus6 >/dev/null 2>&1; then
        qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    fi
}

apply_ksplash() {
    XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
    mkdir -p "$XDG_CONFIG_HOME"
    info "Applying Catppuccin Mocha KDE Splash Screen (Catppuccin-Mocha-Blue)..."
    if command -v kwriteconfig6 >/dev/null 2>&1; then
        kwriteconfig6 --file "$XDG_CONFIG_HOME/ksplashrc" --group KSplash --key Engine KSplashQML || true
        kwriteconfig6 --file "$XDG_CONFIG_HOME/ksplashrc" --group KSplash --key Theme Catppuccin-Mocha-Blue || true
    else
        cat > "$XDG_CONFIG_HOME/ksplashrc" <<'EOF'
[KSplash]
Engine=KSplashQML
Theme=Catppuccin-Mocha-Blue
EOF
    fi
    success "KDE Splash Screen set to Catppuccin-Mocha-Blue."
}

apply_kickoff_icon() {
    XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
    APPLETS_RC="$XDG_CONFIG_HOME/plasma-org.kde.plasma.desktop-appletsrc"
    if [ ! -f "$APPLETS_RC" ]; then
        return 0
    fi
    if ! command -v python3 >/dev/null 2>&1; then
        return 0
    fi

    info "Setting Kickoff Start button icon to cachyos-mocha..."
    python3 - "$APPLETS_RC" <<'PY'
import pathlib, re, sys

path = pathlib.Path(sys.argv[1])
text = path.read_text()
lines = text.splitlines()

kickoff_sections = []
current = None
for line in lines:
    s = line.strip()
    if s.startswith("[") and s.endswith("]"):
        current = s
    elif current and s == "plugin=org.kde.plasma.kickoff":
        kickoff_sections.append(current)

if not kickoff_sections:
    sys.exit(0)

changed = False
for sec in kickoff_sections:
    gen_header = f"{sec}[Configuration][General]"
    idx = None
    for i, line in enumerate(lines):
        if line.strip() == gen_header:
            idx = i
            break
    if idx is not None:
        end = len(lines)
        for j in range(idx + 1, len(lines)):
            if lines[j].strip().startswith("["):
                end = j
                break
        icon_idx = None
        for j in range(idx + 1, end):
            if re.match(r"^icon\s*=", lines[j].strip()):
                icon_idx = j
                break
        if icon_idx is not None:
            if lines[icon_idx].strip() != "icon=cachyos-mocha":
                lines[icon_idx] = "icon=cachyos-mocha"
                changed = True
        else:
            lines.insert(idx + 1, "icon=cachyos-mocha")
            changed = True
    else:
        # Insert after the kickoff section
        sec_idx = lines.index(sec)
        end = len(lines)
        for j in range(sec_idx + 1, len(lines)):
            if lines[j].strip().startswith("["):
                end = j
                break
        lines.insert(end, "")
        lines.insert(end + 1, gen_header)
        lines.insert(end + 2, "icon=cachyos-mocha")
        changed = True

if changed:
    path.write_text("\n".join(lines) + "\n")
PY
    success "Start button icon set to cachyos-mocha."
}

apply_theme() {
    if [ "$APPLY_MODE" = "style" ]; then
        if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
            info "Applying Color Scheme: N0vaGlassDark..."
            plasma-apply-colorscheme N0vaGlassDark || true
        fi

        if command -v plasma-apply-desktoptheme >/dev/null 2>&1; then
            info "Applying Plasma Style: n0va-glass..."
            plasma-apply-desktoptheme n0va-glass || true
        else
            warn "plasma-apply-desktoptheme not found; select 'n0va Glass' in System Settings -> Plasma Style."
        fi

        apply_window_decoration
        apply_ksplash
        apply_kickoff_icon
    elif [ "$APPLY_MODE" = "global" ]; then
        if command -v plasma-apply-lookandfeel >/dev/null 2>&1; then
            info "Applying Global Theme: dev.n0va.glass..."
            plasma-apply-lookandfeel -a dev.n0va.glass || true
        elif command -v lookandfeeltool >/dev/null 2>&1; then
            info "Applying Global Theme: dev.n0va.glass..."
            lookandfeeltool -a dev.n0va.glass || true
        else
            warn "plasma-apply-lookandfeel/lookandfeeltool not found; select 'n0va Glass' in System Settings -> Global Theme."
        fi

        apply_window_decoration
        apply_ksplash
        apply_kickoff_icon
    fi
}

reload_plasmashell() {
    if [ "$RELOAD_PLASMA" -ne 1 ]; then
        return 0
    fi

    if [ -z "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]; then
        return 0
    fi

    if ! command -v plasmashell >/dev/null 2>&1; then
        return 0
    fi

    if ! pgrep -x plasmashell >/dev/null 2>&1; then
        return 0
    fi

    info "Reloading plasmashell..."
    if command -v systemctl >/dev/null 2>&1 && systemctl --user list-unit-files plasma-plasmashell.service >/dev/null 2>&1; then
        systemctl --user restart plasma-plasmashell.service
        success "Plasma Shell reloaded via systemd."
    elif command -v kquitapp6 >/dev/null 2>&1 && command -v kstart >/dev/null 2>&1; then
        kquitapp6 plasmashell >/dev/null 2>&1 || true
        sleep 1
        kstart plasmashell >/dev/null 2>&1 &
        success "Plasma Shell reloaded."
    elif command -v plasmashell >/dev/null 2>&1; then
        nohup plasmashell --replace >/dev/null 2>&1 &
        success "Plasma Shell reload triggered."
    fi
}

patch_control_station() {
    cs_dir="$XDG_DATA_HOME/plasma/plasmoids/KdeControlStation/contents/ui"
    cs_battery="$cs_dir/components/Battery.qml"
    if [ -f "$cs_battery" ] && grep -q 'batteryControl\.hasBatteries' "$cs_battery"; then
        sed -i 's/batteryControl\.hasBatteries/batteryControl.hasCumulative/g' "$cs_battery"
        success "Patched KdeControlStation Battery.qml to hide battery unless a real system battery exists"
    fi

    cs_flat="$cs_dir/layouts/Flat.qml"
    if [ -f "$cs_flat" ] && grep -q 'visibleWidgets > 5 ? (root.sectionHeight \* 1.5) :  root.sectionHeight' "$cs_flat"; then
        sed -i \
            -e 's|Layout.preferredHeight: visibleWidgets > 5 ? (root.sectionHeight \* 1.5) :  root.sectionHeight|Layout.preferredHeight: visibleWidgets > 5 ? (root.sectionHeight * 1.5) : (visibleWidgets > 1 ? root.sectionHeight : root.sectionHeight * 0.55)|g' \
            -e 's|Layout.maximumHeight: root.sectionHeight \* 1.5|Layout.maximumHeight: Layout.preferredHeight|g' \
            -e 's|Layout.maximumHeight: parent.height / 2|Layout.maximumHeight: buttonsColumn.visibleWidgets > 1 ? (parent.height / 2) : parent.height|g' \
            "$cs_flat"
        success "Patched KdeControlStation Flat.qml to collapse empty toggle row when <= 4 buttons are shown"
    fi
}

install_entry "$DESKTOPTHEME_SRC" "$DESKTOPTHEME_DST" "Plasma Style (n0va-glass)"
install_entry "$LOOKANDFEEL_SRC" "$LOOKANDFEEL_DST" "Global Theme (dev.n0va.glass)"
[ -d "$CATPPUCCIN_LNF_SRC" ] && install_entry "$CATPPUCCIN_LNF_SRC" "$CATPPUCCIN_LNF_DST" "Look-and-Feel / Splash (Catppuccin-Mocha-Blue)"
install_entry "$AURORAE_SRC" "$AURORAE_DST" "Aurorae Window Decoration (n0va-glass)"
install_entry "$COLORSCHEME_SRC" "$COLORSCHEME_DST" "Color Scheme (N0vaGlassDark)"
if [ -f "$START_ICON_SRC" ]; then
    install_entry "$START_ICON_SRC" "$START_ICON_DST" "Start Icon (cachyos-mocha)"
    install_entry "$START_ICON_SRC" "$START_ICON_HICOLOR_DST" "Start Icon hicolor (cachyos-mocha)"
fi
patch_control_station
clear_plasma_cache
apply_theme
reload_plasmashell

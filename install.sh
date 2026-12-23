#!/usr/bin/env sh
set -eu

# Color constants for terminal output
ESC=$(printf '\033')
RED="${ESC}[0;31m"
GREEN="${ESC}[0;32m"
BLUE="${ESC}[0;34m"
PURPLE="${ESC}[0;35m"
NC="${ESC}[0m"

info()    { printf '%s[INFO]%s %s\n' "$BLUE" "$NC" "$1"; }
success() { printf '%s[OK]%s %s\n' "$GREEN" "$NC" "$1"; }
warn()    { printf '%s[WARN]%s %s\n' "$RED" "$NC" "$1"; }

print_banner() {
    cat << "EOF"
  ██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗
  ██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝
  ██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗
  ██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║
  ██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║
  ╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝
EOF
    printf '%s%s%s\n\n' "$PURPLE" "   >>> Cross-Distro Automated Setup & mise Dotfiles Bootstrap <<<" "$NC"
}

# 1. Path & XDG Setup
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$XDG_CONFIG_HOME" "$LOCAL_BIN"

case ":$PATH:" in
    *:"$LOCAL_BIN":*) ;;
    *) export PATH="$LOCAL_BIN:$PATH" ;;
esac

# 2. Package Manager Detection
detect_pm() {
    if command -v pacman >/dev/null 2>&1; then echo "pacman"
    elif command -v apt-get >/dev/null 2>&1; then echo "apt"
    elif command -v dnf >/dev/null 2>&1; then echo "dnf"
    elif command -v zypper >/dev/null 2>&1; then echo "zypper"
    elif command -v apk >/dev/null 2>&1; then echo "apk"
    elif command -v xbps-install >/dev/null 2>&1; then echo "xbps"
    elif command -v brew >/dev/null 2>&1; then echo "brew"
    else echo "unknown"; fi
}

print_banner
PM=$(detect_pm)
info "Detected package manager: $PM"

# 3. Install Base System Packages
SUDO="sudo"
if [ "$(id -u)" -eq 0 ] || ! command -v sudo >/dev/null 2>&1; then
    SUDO=""
fi

has_desktop_env() {
    [ -z "${SSH_CONNECTION:-}" ] && [ -z "${SSH_TTY:-}" ] && \
        [ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}${XDG_CURRENT_DESKTOP:-}${DESKTOP_SESSION:-}" ]
}

install_packages() {
    info "Installing base packages required by shell aliases & tools..."
    DESKTOP_EXTRAS=""
    if has_desktop_env; then
        info "Desktop environment detected; including fastfetch album-art & clipboard dependencies."
        DESKTOP_EXTRAS="imagemagick chafa wl-clipboard"
    fi

    case "$PM" in
        pacman)
            # shellcheck disable=SC2086
            $SUDO pacman -S --needed --noconfirm \
                git zsh neovim tmux curl fastfetch \
                eza bat zoxide fzf ripgrep fd lsd jq trash-cli $DESKTOP_EXTRAS
            ;;
        apt)
            $SUDO apt-get update -y
            # shellcheck disable=SC2086
            $SUDO apt-get install -y \
                git zsh neovim tmux curl ca-certificates \
                bat fzf ripgrep fd-find zoxide lsd jq trash-cli $DESKTOP_EXTRAS

            mkdir -p "$LOCAL_BIN"
            command -v fdfind >/dev/null 2>&1 && ln -sf "$(command -v fdfind)" "$LOCAL_BIN/fd"
            command -v batcat >/dev/null 2>&1 && ln -sf "$(command -v batcat)" "$LOCAL_BIN/bat"
            ;;
        dnf)
            # Core packages guaranteed in BaseOS/AppStream (Rocky / RHEL / Alma / Fedora)
            # Skip 'curl' if curl-minimal is already present to avoid Rocky 9 package conflicts
            DNF_CORE="git zsh tmux jq tar unzip"
            command -v curl >/dev/null 2>&1 || DNF_CORE="$DNF_CORE curl"
            # shellcheck disable=SC2086
            $SUDO dnf install -y $DNF_CORE || true

            # Enable EPEL on RHEL/Rocky/Alma so modern CLI tools are available
            if [ -f /etc/os-release ] && grep -qiE 'rocky|almalinux|rhel|centos' /etc/os-release; then
                info "RHEL-family distro detected; enabling EPEL repository..."
                $SUDO dnf install -y epel-release || true
            fi

            # Install optional/modern CLI tools individually so one missing package never aborts dnf
            # shellcheck disable=SC2086
            for pkg in neovim fastfetch bat fzf ripgrep fd-find zoxide eza lsd $DESKTOP_EXTRAS; do
                $SUDO dnf install -y "$pkg" >/dev/null 2>&1 || true
            done

            mkdir -p "$LOCAL_BIN"
            command -v fdfind >/dev/null 2>&1 && ln -sf "$(command -v fdfind)" "$LOCAL_BIN/fd"
            command -v fd-find >/dev/null 2>&1 && ln -sf "$(command -v fd-find)" "$LOCAL_BIN/fd"
            ;;
        zypper)
            # shellcheck disable=SC2086
            $SUDO zypper install -y \
                git zsh neovim tmux curl fastfetch \
                eza bat zoxide fzf ripgrep fd lsd jq $DESKTOP_EXTRAS
            ;;
        apk)
            # shellcheck disable=SC2086
            $SUDO apk add \
                git zsh neovim tmux curl fastfetch \
                eza bat zoxide fzf ripgrep fd lsd jq $DESKTOP_EXTRAS
            ;;
        xbps)
            # shellcheck disable=SC2086
            $SUDO xbps-install -Sy \
                git zsh neovim tmux curl fastfetch \
                eza bat zoxide fzf ripgrep fd lsd jq $DESKTOP_EXTRAS
            ;;
        brew)
            brew install \
                git zsh neovim tmux fastfetch imagemagick chafa \
                eza bat zoxide fzf ripgrep fd lsd jq trash-cli
            ;;
        *)
            warn "Unknown package manager. Please install dependencies manually:"
            warn "git, zsh, curl, fastfetch, eza/exa, bat, zoxide, fzf, ripgrep, fd, lsd, jq, trash-cli"
            ;;
    esac
}

# 4. Install Starship & mise
install_starship() {
    if ! command -v starship >/dev/null 2>&1 && [ ! -f "$LOCAL_BIN/starship" ]; then
        info "Installing Starship prompt..."
        curl -sS https://starship.rs/install.sh | sh -s -- -b "$LOCAL_BIN" -y >/dev/null 2>&1 || true
        success "Starship installed to $LOCAL_BIN/starship"
    fi
}

install_mise() {
    if ! command -v mise >/dev/null 2>&1 && [ ! -x "$LOCAL_BIN/mise" ]; then
        info "Installing mise..."
        curl -fsSL https://mise.run | sh >/dev/null 2>&1 || true
        if [ -x "$LOCAL_BIN/mise" ] || command -v mise >/dev/null 2>&1; then
            success "mise installed."
        else
            warn "Failed to install mise; falling back to manual symlinks."
        fi
    fi
}

# 5. Fallback for cargo-based utilities if native package is missing
install_fallback_cargo_utils() {
    if command -v cargo >/dev/null 2>&1; then
        if ! command -v eza >/dev/null 2>&1 && ! command -v exa >/dev/null 2>&1; then
            info "'eza' not found in system repos. Installing via cargo..."
            cargo install eza
        fi
        if ! command -v zoxide >/dev/null 2>&1; then
            info "'zoxide' not found in system repos. Installing via cargo..."
            cargo install zoxide --locked
        fi
    fi
}

# 6. Deploy Dotfiles via mise dotfiles (with POSIX symlink fallback)
deploy_dotfiles() {
    DOTFILES_DIR="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)"
    XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
    LOCAL_BIN="$HOME/.local/bin"
    mkdir -p "$XDG_CONFIG_HOME" "$LOCAL_BIN"

    # Sanitize CRLF line endings on shell scripts
    info "Sanitizing script line endings to LF..."
    find "$DOTFILES_DIR" -type f \( -name "*.sh" -o -name "*.zsh" -o -name "zshrc" -o -name "*.md" -o -name "*.toml" \) -exec sed -i 's/\r$//' {} + 2>/dev/null || true

    # Link ~/.config/mise (and any other entries under .config/) first so mise loads global config
    if [ -d "$DOTFILES_DIR/.config" ]; then
        for config in "$DOTFILES_DIR/.config"/*; do
            [ -e "$config" ] || continue
            target="$XDG_CONFIG_HOME/$(basename "$config")"
            if [ -e "$target" ] && [ ! -L "$target" ]; then
                rm -rf "$target"
            fi
            ln -snf "$config" "$target"
        done
    fi

    # Link utility scripts into ~/.local/bin if present
    if [ -d "$DOTFILES_DIR/utils" ]; then
        info "Linking utility scripts into $LOCAL_BIN..."
        for script in "$DOTFILES_DIR/utils"/*; do
            if [ -f "$script" ]; then
                chmod +x "$script" 2>/dev/null || true
                ln -sf "$script" "$LOCAL_BIN/$(basename "$script")"
            fi
        done
    fi

    # Primary deployment path: mise dotfiles
    if command -v mise >/dev/null 2>&1; then
        info "Deploying dotfiles with mise dotfiles apply..."
        mise trust "$XDG_CONFIG_HOME/mise/config.toml" >/dev/null 2>&1 || true

        # Include mise shims so fnox is discoverable if already installed
        case ":$PATH:" in
            *:"$HOME/.local/share/mise/shims":*) ;;
            *) export PATH="$HOME/.local/share/mise/shims:$PATH" ;;
        esac

        # Always deploy portable CLI, shell, editor, and Git dotfiles (safe on headless servers like Rocky Linux)
        mise dotfiles apply --force --yes \
            "~/.zshrc" \
            "~/.config/zsh" \
            "~/.config/starship.toml" \
            "~/.config/fastfetch" \
            "~/.config/bat" \
            "~/.config/btop" \
            "~/.config/eza" \
            "~/.config/nano" \
            "~/.config/micro/settings.json" \
            "~/.config/micro/colorschemes" \
            "~/.config/yazi" \
            "~/.config/fnox/config.toml" \
            "~/.gitconfig" \
            "~/.gitconfig-personal" \
            "~/.gitconfig-astralbot" \
            "~/.ssh/allowed_signers" \
            "~/.ssh/personal-ssh.pub" \
            "~/.ssh/astral-ssh.pub"

        # Deploy desktop-only themes & GUI configs only in local desktop environments
        if has_desktop_env; then
            info "Desktop environment detected; deploying KDE Plasma, Konsole, and Spicetify configs..."
            mise dotfiles apply --force --yes \
                "~/.config/spicetify/Themes/catppuccin" \
                "~/.config/plasma-workspace/env/kwin_vram.sh" \
                "~/.config/plasma-workspace/env/ssh_agent.sh" \
                "~/.local/share/plasma/desktoptheme/n0va-glass" \
                "~/.local/share/plasma/look-and-feel/dev.n0va.glass" \
                "~/.local/share/plasma/look-and-feel/Catppuccin-Mocha-Blue" \
                "~/.local/share/aurorae/themes/n0va-glass" \
                "~/.local/share/aurorae/themes/CatppuccinMocha-Modern" \
                "~/.local/share/color-schemes/N0vaGlassDark.colors" \
                "~/.local/share/color-schemes/CatppuccinMochaBlue.colors" \
                "~/.local/share/icons/cachyos-mocha.svg" \
                "~/.local/share/icons/hicolor/scalable/apps/cachyos-mocha.svg" \
                "~/.local/share/icons/Papirus-Dark" \
                "~/.local/share/konsole/Catppuccin-Mocha.colorscheme"
        else
            info "Headless/SSH environment detected; skipping KDE Plasma, Konsole, and Spicetify desktop targets."
        fi

        # Decrypt fnox secrets when age key is present
        if command -v fnox >/dev/null 2>&1 && { [ -f "$XDG_CONFIG_HOME/fnox/age.txt" ] || [ -n "${FNOX_AGE_KEY_FILE:-}" ] || [ -n "${FNOX_AGE_KEY:-}" ]; }; then
            mise dotfiles apply --force --yes "~/.ssh/config"
            if has_desktop_env; then
                mise dotfiles apply --force --yes \
                    "~/.config/fastfetch/spotify.conf" \
                    "~/.config/tabby/config.yaml"
            fi
        else
            info "No fnox age key detected; skipping encrypted targets (add ~/.config/fnox/age.txt and run 'mise dot apply' to decrypt)."
        fi
        success "Dotfiles deployed via mise."
        return 0
    fi

    # Offline / fallback linking if mise is unavailable
    warn "mise not found; applying fallback symlinks..."
    [ -d "$DOTFILES_DIR/zsh" ] && ln -snf "$DOTFILES_DIR/zsh" "$XDG_CONFIG_HOME/zsh"
    [ -f "$DOTFILES_DIR/zsh/zshrc" ] && ln -sf "$DOTFILES_DIR/zsh/zshrc" "$HOME/.zshrc"
    [ -f "$DOTFILES_DIR/starship.toml" ] && ln -sf "$DOTFILES_DIR/starship.toml" "$XDG_CONFIG_HOME/starship.toml"
    [ -d "$DOTFILES_DIR/fastfetch" ] && ln -snf "$DOTFILES_DIR/fastfetch" "$XDG_CONFIG_HOME/fastfetch"
    if [ -f "$DOTFILES_DIR/theme/install.sh" ]; then
        sh "$DOTFILES_DIR/theme/install.sh" --no-reload
    fi
    success "Dotfiles linked via fallback."
}

# Execution flow
set +e
install_packages
set -e

install_starship
install_mise
install_fallback_cargo_utils
deploy_dotfiles

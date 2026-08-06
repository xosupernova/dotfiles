#!/usr/bin/env sh
set -eu

# Color constants for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

info()    { printf "${BLUE}[INFO]${NC} %s\n" "$1"; }
success() { printf "${GREEN}[OK]${NC} %s\n" "$1"; }
warn()    { printf "${RED}[WARN]${NC} %s\n" "$1"; }

print_banner() {
    cat << "EOF"
  ██████╗  ██████╗ ████████╗███████╗██╗██╗     ███████╗███████╗
  ██╔══██╗██╔═══██╗╚══██╔══╝██╔════╝██║██║     ██╔════╝██╔════╝
  ██║  ██║██║   ██║   ██║   █████╗  ██║██║     █████╗  ███████╗
  ██║  ██║██║   ██║   ██║   ██╔══╝  ██║██║     ██╔══╝  ╚════██║
  ██████╔╝╚██████╔╝   ██║   ██║     ██║███████╗███████╗███████║
  ╚═════╝  ╚═════╝    ╚═╝   ╚═╝     ╚═╝╚══════╝╚══════╝╚══════╝
EOF
    printf "${PURPLE}%s${NC}\n\n" "   >>> Cross-Distro Automated Setup & Dotfiles Synchronizer <<<"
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

# 3. Install Packages Required by Modern Shell Aliases, Utilities & Scripts
install_packages() {
    info "Installing packages required by shell aliases & tools..."

    case "$PM" in
        pacman)
            sudo pacman -S --needed --noconfirm \
                git zsh neovim tmux stow \
                eza bat zoxide fzf ripgrep fd lsd jq trash-cli
            ;;
        apt)
            sudo apt-get update -y
            sudo apt-get install -y \
                git zsh neovim tmux stow \
                bat fzf ripgrep fd-find zoxide lsd jq trash-cli
            
            mkdir -p "$LOCAL_BIN"
            command -v fdfind >/dev/null 2>&1 && ln -sf "$(command -v fdfind)" "$LOCAL_BIN/fd"
            command -v batcat >/dev/null 2>&1 && ln -sf "$(command -v batcat)" "$LOCAL_BIN/bat"
            ;;
        dnf)
            sudo dnf install -y \
                git zsh neovim tmux stow \
                eza bat zoxide fzf ripgrep fd-find lsd jq || true
            
            mkdir -p "$LOCAL_BIN"
            command -v fdfind >/dev/null 2>&1 && ln -sf "$(command -v fdfind)" "$LOCAL_BIN/fd"
            command -v fd-find >/dev/null 2>&1 && ln -sf "$(command -v fd-find)" "$LOCAL_BIN/fd"
            ;;
        zypper)
            sudo zypper install -y \
                git zsh neovim tmux stow \
                eza bat zoxide fzf ripgrep fd lsd jq
            ;;
        apk)
            sudo apk add \
                git zsh neovim tmux stow \
                eza bat zoxide fzf ripgrep fd lsd jq
            ;;
        xbps)
            sudo xbps-install -Sy \
                git zsh neovim tmux stow \
                eza bat zoxide fzf ripgrep fd lsd jq
            ;;
        brew)
            brew install \
                git zsh neovim tmux stow \
                eza bat zoxide fzf ripgrep fd lsd jq trash-cli
            ;;
        *)
            warn "Unknown package manager. Please install dependencies manually:"
            warn "eza/exa, bat, zoxide, fzf, ripgrep, fd, lsd, jq, trash-cli"
            ;;
    esac
}

# 4. Install Starship Prompt Separately
install_starship() {
    if ! command -v starship >/dev/null 2>&1 && [ ! -f "$LOCAL_BIN/starship" ]; then
        info "Installing Starship prompt..."
        curl -sS https://starship.rs/install.sh | sh -s -- -b "$LOCAL_BIN" -y >/dev/null 2>&1 || true
        success "Starship installed to $LOCAL_BIN/starship"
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

# 6. Sanitize Line Endings and Link Dotfiles
link_repo_files() {
    DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
    XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
    LOCAL_BIN="$HOME/.local/bin"
    mkdir -p "$XDG_CONFIG_HOME" "$LOCAL_BIN"

    # Sanitize CRLF line endings on shell scripts
    info "Sanitizing script line endings to LF..."
    find "$DOTFILES_DIR" -type f \( -name "*.sh" -o -name "*.zsh" -o -name "zshrc" -o -name "*.md" \) -exec sed -i 's/\r$//' {} + 2>/dev/null || true

    # Link Zsh configuration (~/.config/zsh and ~/.zshrc)
    if [ -d "$DOTFILES_DIR/zsh" ]; then
        info "Linking zsh directory to $XDG_CONFIG_HOME/zsh..."
        ln -snf "$DOTFILES_DIR/zsh" "$XDG_CONFIG_HOME/zsh"
        
        if [ -f "$DOTFILES_DIR/zsh/zshrc" ]; then
            ln -sf "$DOTFILES_DIR/zsh/zshrc" "$HOME/.zshrc"
        elif [ -f "$DOTFILES_DIR/zsh/.zshrc" ]; then
            ln -sf "$DOTFILES_DIR/zsh/.zshrc" "$HOME/.zshrc"
        fi
    fi

    # Link Fastfetch configuration (~/.config/fastfetch)
    if [ -d "$DOTFILES_DIR/fastfetch" ]; then
        info "Linking fastfetch directory to $XDG_CONFIG_HOME/fastfetch..."
        ln -snf "$DOTFILES_DIR/fastfetch" "$XDG_CONFIG_HOME/fastfetch"

        # Ensure config.jsonc fallback exists inside fastfetch directory
        if [ ! -f "$DOTFILES_DIR/fastfetch/config.jsonc" ]; then
            if [ -f "$DOTFILES_DIR/fastfetch/konsole.jsonc" ]; then
                ln -sf "$DOTFILES_DIR/fastfetch/konsole.jsonc" "$DOTFILES_DIR/fastfetch/config.jsonc"
            elif [ -f "$DOTFILES_DIR/fastfetch/kitty.jsonc" ]; then
                ln -sf "$DOTFILES_DIR/fastfetch/kitty.jsonc" "$DOTFILES_DIR/fastfetch/config.jsonc"
            fi
        fi
    fi

    # Link any subdirectories inside .config/ if present
    if [ -d "$DOTFILES_DIR/.config" ]; then
        for config in "$DOTFILES_DIR/.config"/*; do
            [ -e "$config" ] || continue
            ln -snf "$config" "$XDG_CONFIG_HOME/$(basename "$config")"
        done
    fi

    # Link Utility scripts into ~/.local/bin
    if [ -d "$DOTFILES_DIR/utils" ]; then
        info "Linking utility scripts into $LOCAL_BIN..."
        for script in "$DOTFILES_DIR/utils"/*; do
            if [ -f "$script" ]; then
                chmod +x "$script" 2>/dev/null || true
                ln -sf "$script" "$LOCAL_BIN/$(basename "$script")"
            fi
        done
    fi

    success "Dotfiles linked successfully."
}

# Execution flow
set +e
install_packages
set -e

install_starship
install_fallback_cargo_utils
link_repo_files
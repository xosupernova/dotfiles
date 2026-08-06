# ==============================================================================
# ZSH CONFIGURATION (Distro-Agnostic / Universal Setup)
# ==============================================================================

# XDG Base Directory Standard
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Ensure ~/.local/bin is in PATH immediately so tools like Starship are visible
export PATH="$HOME/.local/bin:$PATH"

# ------------------------------------------------------------------------------
# PERSISTENT HISTORY (Preserved across reboots & active sessions)
# ------------------------------------------------------------------------------
HISTFILE="$XDG_STATE_HOME/zsh/history"
[[ ! -d "$(dirname "$HISTFILE")" ]] && mkdir -p "$(dirname "$HISTFILE")"

HISTSIZE=10000
SAVEHIST=10000

# History Behavior Options
setopt HIST_EXPIRE_DUPS_FIRST # Delete duplicate entries first when trimming history
setopt HIST_IGNORE_DUPS       # Do not record an event that was just recorded again
setopt HIST_IGNORE_ALL_DUPS   # Delete old duplicate entry if new entry is a duplicate
setopt HIST_FIND_NO_DUPS      # Do not display duplicates when searching history
setopt HIST_IGNORE_SPACE      # Do not record an entry starting with a space
setopt HIST_SAVE_NO_DUPS      # Do not write duplicate entries in history file
setopt SHARE_HISTORY          # Share history across all active Zsh terminal sessions

# Oh My Zsh: Core framework initialization
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"

# Theme: Set to empty because 'Starship' handles the visual prompt instead
ZSH_THEME=""

# Plugins: Community tools for git status, syntax coloring, and auto-suggestions
plugins=(git zsh-syntax-highlighting zsh-autosuggestions)

# Auto-download missing Oh My Zsh plugins on fresh distro setups
ZSH_CUSTOM="${ZSH_CUSTOM:-$ZSH/custom}"
if [[ -d "$ZSH" ]]; then
    if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]]; then
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" 2>/dev/null
    fi
    if [[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]]; then
        git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions" 2>/dev/null
    fi

    # Source the Oh My Zsh framework
    source "$ZSH/oh-my-zsh.sh"
else
    # Fallback if Oh My Zsh isn't installed: default prompt + basic completion
    autoload -Uz compinit && compinit
fi

# ------------------------------------------------------------------------------
# MODULAR LOADER: Smart multi-location resolution
# ------------------------------------------------------------------------------

load_config() {
    local target="$1"
    local file_name="$(basename "$target")"
    
    # 1. Check ~/.config/zsh/<file>
    if [[ -f "$XDG_CONFIG_HOME/zsh/$file_name" ]]; then
        source "$XDG_CONFIG_HOME/zsh/$file_name"
    # 2. Check ~/.dotfiles/zsh/<file>
    elif [[ -f "$HOME/.dotfiles/zsh/$file_name" ]]; then
        source "$HOME/.dotfiles/zsh/$file_name"
    # 3. Check ~/.zsh/<file>
    elif [[ -f "$HOME/.zsh/$file_name" ]]; then
        source "$HOME/.zsh/$file_name"
    # 4. Check explicit path passed as argument
    elif [[ -f "$target" ]]; then
        source "$target"
    fi
}

# Load modular config components
load_config "paths.zsh"    # PATH & Environment variables
load_config "aliases.zsh"  # Custom Shortcuts & Aliases
load_config "init.zsh"     # External Tool Initializations (Zoxide, Mise, Starship)

# Force Starship prompt initialization if starship exists
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

# ------------------------------------------------------------------------------
# POST-INIT: Portable Startup Commands & Fastfetch Resolution
# ------------------------------------------------------------------------------

# Resolve dotfiles path dynamically (~/.dotfiles or ~/.config/dotfiles)
DOTFILES_DIR="$HOME/.dotfiles"
[[ ! -d "$DOTFILES_DIR" ]] && [[ -d "$XDG_CONFIG_HOME/dotfiles" ]] && DOTFILES_DIR="$XDG_CONFIG_HOME/dotfiles"

# Run fastfetch script if present, fallback to standard fastfetch or neofetch
if [[ -f "$DOTFILES_DIR/fastfetch/fetch_lastfm.sh" ]]; then
    zsh "$DOTFILES_DIR/fastfetch/fetch_lastfm.sh"
elif command -v fastfetch >/dev/null 2>&1; then
    fastfetch
elif command -v neofetch >/dev/null 2>&1; then
    neofetch
fi
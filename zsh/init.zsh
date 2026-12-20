# shellcheck shell=zsh
# ------------------------------------------------------------------------------
# TOOL INITIALIZATION: Activating Mise, Zoxide, and Starship (Distro-Agnostic)
# ------------------------------------------------------------------------------

# 1. Zoxide: Smart 'jump' navigation (Replaces cd with smarter history)
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh --cmd cd)"
fi

# 2. Mise: Polyglot runtime/language manager (Handles Java, Python, Node, etc.)
# Check system PATH first, then common local installation locations
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
elif [[ -x "$HOME/.local/bin/mise" ]]; then
    eval "$("$HOME/.local/bin/mise" activate zsh)"
elif [[ -x "$HOME/.local/share/mise/bin/mise" ]]; then
    eval "$("$HOME/.local/share/mise/bin/mise" activate zsh)"
fi

# 3. Bitwarden SSH Agent (local sessions only; preserves forwarded SSH agent over SSH)
if [[ -z "${SSH_CONNECTION:-}" ]]; then
    if [[ -S "$HOME/.bitwarden-ssh-agent.sock" ]]; then
        export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
    elif [[ -S "$HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock" ]]; then
        export SSH_AUTH_SOCK="$HOME/.var/app/com.bitwarden.desktop/data/.bitwarden-ssh-agent.sock"
    elif [[ -S "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock" ]]; then
        export SSH_AUTH_SOCK="$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock"
    fi
fi

# 4. Starship: Modern, fast, and customizable terminal prompt
# Initialized last to ensure it captures the full environment state
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a \
--multi"
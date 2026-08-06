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

# 3. Starship: Modern, fast, and customizable terminal prompt
# Initialized last to ensure it captures the full environment state
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi
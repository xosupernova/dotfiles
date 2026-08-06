# shellcheck shell=zsh
# ------------------------------------------------------------------------------
# PATH & ENVIRONMENT: Distro-Agnostic & Portable Setup
# ------------------------------------------------------------------------------

# XDG Base Directory Standard (ensures paths resolve across all distros)
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# PNPM Home
export PNPM_HOME="$XDG_DATA_HOME/pnpm"

# ------------------------------------------------------------------------------
# PATH Construction (Using Zsh's unique array mapping)
# ------------------------------------------------------------------------------
# 'typeset -U path' ensures duplicate entries in PATH are automatically deduplicated
typeset -U path

# Prepend user-space binary directories in order of priority
path=(
    "$PNPM_HOME"
    "$XDG_DATA_HOME/mise/shims"
    "$HOME/.local/bin"
    "$HOME/bin"
    "/usr/local/bin"
    "/usr/local/sbin"
    $path
)

# Export the constructed PATH
export PATH
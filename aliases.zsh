# shellcheck shell=zsh
# ------------------------------------------------------------------------------
# ALIASES: Shortcuts for faster terminal usage (Distro-Agnostic)
# ------------------------------------------------------------------------------

# ------------------------------------------------------------------------------
# Text Editor Shortcuts
# ------------------------------------------------------------------------------
# VSCodium / VSCode Resolution: Native binary -> Flatpak -> Standard Code
if command -v codium >/dev/null 2>&1; then
    # Open VSCodium binary
    alias vsc="codium"
    # Alias code command to VSCodium
    alias code="codium"
elif command -v flatpak >/dev/null 2>&1 && flatpak info com.vscodium.codium >/dev/null 2>&1; then
    # Launch VSCodium Flatpak with native Wayland support
    alias vsc="flatpak run com.vscodium.codium --ozone-platform-hint=auto --enable-features=WaylandWindowDecorations 2>/dev/null"
    # Alias code command to VSCodium Flatpak
    alias code="vsc"
elif command -v code >/dev/null 2>&1; then
    # Fallback to standard VS Code binary
    alias vsc="code"
else
    # Error message when no editor binary is detected
    alias vsc="echo 'VSCodium/VSCode is not installed.'"
fi

# ------------------------------------------------------------------------------
# System Updates & Package Cleaning (Auto-detects PM)
# ------------------------------------------------------------------------------
if command -v pacman >/dev/null 2>&1; then
    # Full Pacman system upgrade
    alias update="sudo pacman -Syu"
    # Clean cached Pacman installation packages
    alias paclean="sudo rm -rf /var/cache/pacman/pkg/download-* && sudo pacman -Sc"
elif command -v apt-get >/dev/null 2>&1; then
    # Refresh repositories and upgrade Apt packages
    alias update="sudo apt update && sudo apt upgrade -y"
    # Purge Apt package cache and remove orphaned dependencies
    alias paclean="sudo apt clean && sudo apt autoremove -y"
elif command -v dnf >/dev/null 2>&1; then
    # Refresh metadata and upgrade DNF packages
    alias update="sudo dnf upgrade --refresh -y"
    # Flush all DNF cache files
    alias paclean="sudo dnf clean all"
elif command -v zypper >/dev/null 2>&1; then
    # Refresh repositories and update Zypper packages
    alias update="sudo zypper refresh && sudo zypper update -y"
    # Clear Zypper local repository caches
    alias paclean="sudo zypper clean --all"
elif command -v apk >/dev/null 2>&1; then
    # Update Alpine package indexes and upgrade
    alias update="sudo apk update && sudo apk upgrade"
    # Clear Alpine APK cache
    alias paclean="sudo apk cache clean"
elif command -v brew >/dev/null 2>&1; then
    # Fetch updates and upgrade Homebrew formula
    alias update="brew update && brew upgrade"
    # Remove stale Homebrew lockfiles and downloads
    alias paclean="brew cleanup"
fi

# ------------------------------------------------------------------------------
# Modern CLI Replacements with Fallbacks
# ------------------------------------------------------------------------------
if command -v batcat >/dev/null 2>&1; then
    # Alias bat command to Debian/Ubuntu batcat binary
    alias bat="batcat"
    # Replace standard cat with syntax-highlighted batcat
    alias cat="batcat"
elif command -v bat >/dev/null 2>&1; then
    # Replace standard cat with syntax-highlighted bat
    alias cat="bat"
fi

if command -v eza >/dev/null 2>&1; then
    # Standard directory listing with icons and grouped folders
    alias ls="eza --icons --group-directories-first"
    # List all files including hidden ones with icons
    alias lsh="eza --icons --group-directories-first -a"
    # Detailed long listing format with human-readable file sizes
    alias ll="eza --icons --group-directories-first -lh"
elif command -v exa >/dev/null 2>&1; then
    # Standard directory listing using exa
    alias ls="exa --icons --group-directories-first"
    # List all files including hidden ones using exa
    alias lsh="exa --icons --group-directories-first -a"
    # Detailed long listing format using exa
    alias ll="exa --icons --group-directories-first -lh"
else
    # Fallback colored standard directory listing
    alias ls="ls --color=auto"
    # Fallback listing including all hidden files
    alias lsh="ls -la --color=auto"
    # Fallback human-readable long format listing
    alias ll="ls -lh --color=auto"
fi

if command -v btop >/dev/null 2>&1; then
    # Modern interactive resource monitor
    alias top="btop"
elif command -v htop >/dev/null 2>&1; then
    # Process viewer replacement for standard top
    alias top="htop"
fi

# ------------------------------------------------------------------------------
# Terminal-Specific Extras
# ------------------------------------------------------------------------------
if command -v kitty >/dev/null 2>&1; then
    # Render inline terminal images via Kitty kitten
    alias icat="kitty +kitten icat"
    # Kitty SSH wrapper for seamless terminfo propagation
    alias kssh="kitty +kitten ssh"
fi

if command -v konsole >/dev/null 2>&1; then
    # Launch Konsole with a specified profile
    alias kprofile="konsole --profile"
    # Quick edit Konsole terminal profiles
    alias kedit="${EDITOR:-nano} ~/.local/share/konsole/*.profile"
fi

# ------------------------------------------------------------------------------
# Fastfetch / System Info Wrappers
# ------------------------------------------------------------------------------
if [ -f "$HOME/.dotfiles/fastfetch/fetch_lastfm.sh" ]; then
    # Custom Fastfetch display with live Last.fm scrobbling and album art
    alias fetch="zsh ~/.dotfiles/fastfetch/fetch_lastfm.sh"
    # Override standard fastfetch with Last.fm artwork wrapper script
    alias fastfetch="zsh ~/.dotfiles/fastfetch/fetch_lastfm.sh"
elif [ -f "$HOME/.dotfiles/fastfetch/fetch_spotify.sh" ]; then
    # Custom Fastfetch display with Spotify metadata integration
    alias fetch="zsh ~/.dotfiles/fastfetch/fetch_spotify.sh"
    # Override standard fastfetch with Spotify wrapper script
    alias fastfetch="zsh ~/.dotfiles/fastfetch/fetch_spotify.sh"
elif command -v fastfetch >/dev/null 2>&1; then
    # Launch system fastfetch summary
    alias fetch="fastfetch"
elif command -v neofetch >/dev/null 2>&1; then
    # Fallback to neofetch summary
    alias fetch="neofetch"
fi

# ------------------------------------------------------------------------------
# Git Shortcuts
# ------------------------------------------------------------------------------
# Display brief repository status
alias gs="git status"
# Stage all current directory changes
alias ga="git add ."
# Commit staged changes with message
alias gc="git commit -m"
# Push commits to remote branch
alias gp="git push"

# ------------------------------------------------------------------------------
# SSH, Clipboards & Dotfiles
# ------------------------------------------------------------------------------
if command -v wl-copy >/dev/null 2>&1; then
    # Copy public SSH key to Wayland clipboard
    alias copypub="cat ~/.ssh/id_ed25519.pub | wl-copy"
elif command -v xclip >/dev/null 2>&1; then
    # Copy public SSH key to X11 clipboard
    alias copypub="cat ~/.ssh/id_ed25519.pub | xclip -selection clipboard"
elif command -v pbcopy >/dev/null 2>&1; then
    # Copy public SSH key to macOS clipboard
    alias copypub="cat ~/.ssh/id_ed25519.pub | pbcopy"
fi

DOTFILES_DIR="$HOME/.dotfiles"
[ ! -d "$DOTFILES_DIR" ] && [ -d "$HOME/.config/dotfiles" ] && DOTFILES_DIR="$HOME/.config/dotfiles"

# Run Git commands inside dotfiles repository directory
alias dots="git -C $DOTFILES_DIR"
# Open dotfiles directory in code editor
alias dotedit="vsc $DOTFILES_DIR"
# Push latest dotfiles changes to remote repository
alias dotpush="git -C $DOTFILES_DIR push"

# ------------------------------------------------------------------------------
# Safety Flags
# ------------------------------------------------------------------------------
# Interactively prompt before removing files
alias rm="rm -i"
# Interactively prompt before overwriting files on copy
alias cp="cp -i"
# Interactively prompt before overwriting files on move
alias mv="mv -i"

# ------------------------------------------------------------------------------
# Power Tools & Diagnostics
# ------------------------------------------------------------------------------
# Re-run last terminal command with elevated sudo privileges
alias fuckyou='sudo $(fc -ln -1)'
# Output system PATH formatted line-by-line
alias path='echo $PATH | tr ":" "\n"'

if command -v hostname >/dev/null 2>&1 && hostname -I >/dev/null 2>&1; then
    # Print local LAN IP address alongside external WAN IP
    alias myip="hostname -I | awk '{print \$1}' && curl -s ifconfig.me && echo"
else
    # Query public external WAN IP address
    alias myip="curl -s ifconfig.me && echo"
fi

if command -v lsof >/dev/null 2>&1; then
    # List active listening TCP ports via lsof
    alias ports="sudo lsof -iTCP -sTCP:LISTEN -P -n"
elif command -v ss >/dev/null 2>&1; then
    # List active listening ports via socket statistics (ss)
    alias ports="sudo ss -tulpn | grep LISTEN"
fi

# Display disk usage of current items sorted by size
alias usage="du -sh * 2>/dev/null | sort -h"

# ------------------------------------------------------------------------------
# Configuration & Shell Helpers
# ------------------------------------------------------------------------------
ZSH_MAIN_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/zsh/.zshrc"
[ ! -f "$ZSH_MAIN_CONF" ] && ZSH_MAIN_CONF="$HOME/.zshrc"

# Open primary Zsh configuration file in default editor
alias zconf="${EDITOR:-nano} $ZSH_MAIN_CONF"
# Reload active Zsh configuration into memory
alias reload="source $ZSH_MAIN_CONF"

# ------------------------------------------------------------------------------
# Alias Helper & Viewer (Parses active aliases + exact comments/sections)
# ------------------------------------------------------------------------------
unalias aliashelp help 2>/dev/null

aliashelp() {
    local target_file="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/zsh/aliases"
    [[ ! -f "$target_file" ]] && target_file="$HOME/.dotfiles/zsh/aliases"
    [[ ! -f "$target_file" ]] && target_file="${XDG_CONFIG_HOME:-$HOME/.config}/zsh/aliases.zsh"
    [[ ! -f "$target_file" ]] && target_file="$HOME/.config/zsh/aliases.zsh"
    [[ ! -f "$target_file" ]] && target_file="$HOME/.zshrc"

    local pager_cmd="${PAGER:-less}"

    alias | awk -v file="$target_file" '
        BEGIN {
            section = "General Shortcuts"
            while ((getline line < file) > 0) {
                # 1. Match Section Headers (# ---- Section Name ----)
                if (line ~ /^[[:space:]]*#[[:space:]]*-+/) {
                    sub(/^[[:space:]]*#[[:space:]]*-+[[:space:]]*/, "", line)
                    sub(/[[:space:]]*-+[[:space:]]*$/, "", line)
                    if (line != "") section = line
                    comment = ""
                } 
                # 2. Match Inline Comments
                else if (line ~ /^[[:space:]]*#/) {
                    if (line !~ /shellcheck/) {
                        sub(/^[[:space:]]*#[[:space:]]*/, "", line)
                        comment = (comment ? comment " | " : "") line
                    }
                } 
                # 3. Associate FIRST Comment or Section with Alias key
                else if (line ~ /^[[:space:]]*alias[[:space:]]/) {
                    match(line, /alias[[:space:]]+([^=]+)=/, arr)
                    key = arr[1]
                    if (key != "") {
                        if (!(key in desc_map)) {
                            desc_map[key] = (comment ? comment : section)
                        }
                    }
                    comment = ""
                } 
                # Reset inline comment buffer on blank line
                else if (line ~ /^[[:space:]]*$/) {
                    comment = ""
                }
            }
            close(file)
        }

        # Format Memory Aliases
        {
            match($0, /^([^=]+)=(.*)$/, arr)
            name = arr[1]
            cmd = arr[2]

            gsub(/^'\''|'\''$/, "", cmd)

            if (name == "aliashelp" || name == "help") next
            if (!(name in desc_map)) next  # Only display aliases explicitly defined in your config file

            printf "\033[1;32m%-12s\033[0m \033[1;34m->\033[0m \033[0;37m%-48s\033[0m \033[0;90m# %s\033[0m\n", name, cmd, desc_map[name]
        }
    ' | eval "$pager_cmd -R"
}

alias help="aliashelp"
alias aliashelp="aliashelp"
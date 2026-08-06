# 🚀 .dotfiles

[![Zsh](https://img.shields.io/badge/Zsh-F15A24?logo=zsh&logoColor=fff)](https://www.zsh.org/)
[![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black)](https://www.linux.org/)
[![Prompt](https://img.shields.io/badge/Starship-DD0B78?logo=starship&logoColor=white)](https://starship.rs/)
[![License](https://img.shields.io/badge/MIT%20License-blue?logo=legal&logoColor=white)](LICENSE)

Modular, distro-agnostic Zsh configuration optimized for high performance, smart fallbacks, and multi-machine setups.

---

## 📂 Architecture

```text
.
├── .github/
│   ├── workflows/
│   │   └── lint.yml          # ShellCheck and dotfiles validation CI
│   └── docs/
│       └── ZSH.md            # 💡 Full Alias & Workflow Cheatsheet
├── zsh/
│   ├── zshrc                 # Main framework init & persistent history
│   ├── aliases.zsh           # Interactive aliases & self-documenting viewer
│   ├── paths.zsh             # PATH & XDG environment exports
│   └── init.zsh              # External tool integrations (Starship, Zoxide, Mise)
├── fastfetch/
│   ├── config.jsonc          # Primary Fastfetch layout configuration
│   ├── kitty.jsonc           # Fastfetch preset optimized for Kitty
│   ├── konsole.jsonc         # Fastfetch preset optimized for Konsole
│   ├── fetch_lastfm.sh       # Script wrapper for Last.fm scrobble & album art
│   └── fetch_spotify.sh      # Script wrapper for Spotify metadata integration
├── install.sh                # Automated cross-distro deployment script
├── LICENSE                   # License details
└── README.md                 # Project documentation
```

---

## ⚡ Quick-Link Aliases

Your aliases include built-in fallback detection and dynamic comments accessible anytime in your terminal by running `help` or `aliashelp`:

| Command | Action |
| --- | --- |
| `update` | Smart system upgrade (auto-detects `pacman`, `dnf`, `apt`, `brew`, etc.) |
| `paclean` | Cleans package manager caches and removes orphan dependencies |
| `help` / `aliashelp` | Launches interactive colorized viewer listing all active hotkeys |
| `zconf` | Opens main Zsh config file in `$EDITOR` |
| `reload` | Instantly reloads active Zsh configuration into memory |
| `copypub` | Copies SSH public key (`id_ed25519.pub`) to clipboard (Wayland / X11 / macOS) |
| `dots` | Direct `git` access targeting this dotfiles repository |
| `dotedit` | Opens dotfiles directory directly in VSCodium / VS Code |

---

## 🛠️ Quick Start

### 1. Clone & Install

```zsh
git clone git@github.com:xo_supernova/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
chmod +x install.sh
./install.sh
```

### 2. Apply Changes

```zsh
source ~/.zshrc # or type 'reload'
```

---

## ⚙️ Key Features

* **Self-Documenting Viewer (`help`):** Parses active memory aliases alongside inline comments in `aliases.zsh`, filtering out unused system defaults.
* **Distro-Agnostic Package Management:** Single `update` and `paclean` commands automatically map to `dnf`, `pacman`, `apt`, `zypper`, `apk`, or `brew`.
* **Persistent History:** Retains up to 10,000 deduplicated history entries in `$XDG_STATE_HOME/zsh/history` across reboots and parallel terminal sessions.
* **Smart Binary Resolution:** Gracefully degrades across terminal tools (e.g., `eza` -> `exa` -> `ls`, `btop` -> `htop` -> `top`, `batcat` -> `bat` -> `cat`).

> **Note:** Requires a [Nerd Font](https://www.nerdfonts.com/) (e.g., JetBrainsMono, FiraCode) installed and selected in your terminal for Starship prompt icons to render properly.
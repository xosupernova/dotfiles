# 🚀 .dotfiles

[![Zsh](https://img.shields.io/badge/Zsh-F15A24?logo=zsh&logoColor=fff)](https://www.zsh.org/)
[![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black)](https://www.linux.org/)
[![mise](https://img.shields.io/badge/mise-7C3AED?logo=gnubash&logoColor=white)](https://mise.jdx.dev/dotfiles.html)
[![Prompt](https://img.shields.io/badge/Starship-DD0B78?logo=starship&logoColor=white)](https://starship.rs/)
[![License](https://img.shields.io/badge/MIT%20License-blue?logo=legal&logoColor=white)](LICENSE)

Modular, distro-agnostic Zsh & KDE Plasma 6 dotfiles managed declaratively with [`mise dotfiles`](https://mise.jdx.dev/dotfiles.html).

---

## 📂 Architecture

```text
.
├── .config/
│   └── mise/
│       └── config.toml       # Global mise tools, [dotfiles] symlinks & tasks
├── .github/
│   ├── workflows/
│   │   ├── lint.yml          # ShellCheck and Biome CI
│   │   └── test.yml          # Cross-distro installer CI (Ubuntu, Arch, Fedora)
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
│   └── fetch_spotify.sh      # Desktop-only Spotify API now-playing & album art
├── fnox/
│   └── config.toml           # Age-encrypted secret files (public key + ciphertext only)
├── git/
│   ├── gitconfig.tmpl        # Cross-OS Git config Tera template (Linux/macOS/Windows)
│   ├── gitconfig-personal    # Personal Git identity & Bitwarden SSH signing key
│   ├── gitconfig-astralbot   # AstralBot Git identity & Bitwarden SSH signing key
│   └── allowed_signers       # Trusted SSH commit signing keys for git verification
├── theme/
│   ├── aurorae/
│   │   └── n0va-glass/       # Dark emerald KWin Aurorae window decoration
│   ├── color-schemes/
│   │   └── N0vaGlassDark.colors # Matching dark emerald KDE application color scheme
│   ├── desktoptheme/
│   │   └── n0va-glass/       # Frosted-glass KDE Plasma 6 Style (SVGs, blur masks, colors)
│   ├── look-and-feel/
│   │   └── dev.n0va.glass/   # Ultrawide Global Theme bundle & panel layout
│   └── install.sh            # Live Plasma/KWin theme applier & plasmashell reloader
├── starship.toml             # Starship prompt configuration
├── install.sh                # Cross-distro bootstrap shim (installs deps + mise dot apply)
├── LICENSE                   # License details
└── README.md                 # Project documentation
```

---

## 🛠️ Quick Start

### Option A: Direct via `mise` (Recommended)

```zsh
# Install mise if you don't have it yet
curl -fsSL https://mise.run | sh

# Clone dotfiles, link ~/.config/mise, deploy symlinks, and install tools
mise bootstrap --from https://github.com/xosupernova/dotfiles.git \
  --from-dir ~/.dotfiles \
  --config-dir .config/mise
```

### Option B: Full Cross-Distro Bootstrap (`install.sh`)

```zsh
git clone git@github.com:xosupernova/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
chmod +x install.sh
./install.sh
source ~/.zshrc # or type 'reload'
```

### Restoring Encrypted Secrets (`fnox`)

To decrypt `~/.config/fastfetch/spotify.conf` on a new desktop, copy your backed-up age key to `~/.config/fnox/age.txt` (`chmod 600`) and run `mise dot apply`.

---

## ⚡ Daily `mise` Workflows & Tasks

Because `.config/mise/config.toml` is your global `mise` config, these work from any directory:

| Command | Action |
| --- | --- |
| `mise dot status` (`mise run dot:status`) | Show status of all managed dotfiles & tracked GUI config history |
| `mise dot diff` (`mise run dot:diff`) | Preview pending dotfile changes |
| `mise dot apply` (`mise run dot:apply`) | Deploy symlinks, render `~/.gitconfig`, and decrypt `spotify.conf` via `fnox` |
| `mise dot save` (`mise run dot:save`) | Checkpoint tracked GUI configs (VSCodium settings/snippets, Konsole profiles) |
| `mise bootstrap` | Set Zsh login shell, enable `mise-history` watcher, deploy dotfiles & tools |
| `mise install` | Install all global dev runtimes & CLIs (`node`, `python`, `rust`, `go`, `gh`, `fnox`, etc.) |
| `mise run desktop:setup` | Install CachyOS/Arch desktop extras (`spotify-launcher`, `syncthing`, `imagemagick`, `chafa`, `fastfetch`) |
| `mise run theme:apply` | Apply `n0va-glass` Plasma Style, Aurorae window decoration, and color scheme |
| `mise run theme:apply-global` | Apply full `dev.n0va.glass` Global Theme (including ultrawide panel layout) |
| `mise run fetch:setup` | Manually configure Spotify Web API credentials for `fetch_spotify.sh` |

---

## ⚙️ Quick-Link Shell Aliases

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

> **Note:** Requires a [Nerd Font](https://www.nerdfonts.com/) (e.g., JetBrainsMono, FiraCode) installed and selected in your terminal for Starship prompt icons to render properly.


## Catppuccin Mocha Migration — Status & TODO

### Done
- **Starship (`starship.toml`):** Switched to `catppuccin_mocha` palette (all 4 palettes included); styled `character`, `git_branch`, and `directory`.
- **Fastfetch (`config.jsonc`, `konsole.jsonc`, `tabby.jsonc`):** Updated keys/title/output/separator to Catppuccin Mocha; added `tabby.jsonc` with `chafa`.
- **Spotify fetch (`fastfetch/fetch_spotify.sh`):** Added Tabby detection, `chafa` `--color-space din99d` flags, dynamic terminal-width truncation, and Mocha colors in `jq` config.
- **Zsh (`zsh/catppuccin_mocha-zsh-syntax-highlighting.zsh`, `zsh/zshrc`, `zsh/init.zsh`):** Added Mocha syntax-highlighting theme (auto-downloaded if missing), `FZF_DEFAULT_OPTS` with Mocha colors, standalone plugin fallback (no Oh My Zsh), and `y()` yazi wrapper.
- **Cleanup:**
  - [x] Removed duplicate `# Build dynamic runtime config safely with jq` comment in `fastfetch/fetch_spotify.sh`.
  - [x] Removed redundant `.config/starship/starship.toml` (root `starship.toml` is symlinked to `~/.config/starship.toml`).
  - [x] Added cloned Zsh plugin dirs and `changes.patch` to `.gitignore`.
- **Apps & System:**
  - [x] **Tabby config sync (with `fnox`):** Encrypted `~/.config/tabby/config.yaml` in `fnox/config.toml` and wired into `mise` (`mode = "fnox"`, plus `mise run tabby:save` / `mise run tabby:apply-win` for Windows `%APPDATA%\Tabby\config.yaml`).
  - [x] **GRUB:** Imported `catppuccin-mocha` theme into `grub/themes/catppuccin-mocha/` with `grub/install.sh` (`mise run grub:install`).
  - [x] **KDE Plasma & Login Screen:** Migrated `n0va-glass` (`N0vaGlassDark.colors`, Plasma Style `colors`, and all 5 frosted-glass SVGs) to Catppuccin Mocha with Mauve/Lavender accents, synced official `Catppuccin-Mocha-Blue` / `CatppuccinMocha-Modern` / `CatppuccinMochaBlue.colors` + `plasma-env/kwin_vram.sh`, added `mise run theme:cursors`, and added `theme/install-login.sh` (`mise run theme:install-login`) for `plasma-login-manager`.
  - [x] **Thunderbird:** Imported `catppuccin-mocha-blue` XPI into `thunderbird/extensions/` with `thunderbird/install.sh` (`mise run thunderbird:theme`).
  - [x] **Spotify (Spicetify):** Installed `spicetify-cli` (`chaotic-aur`), imported official `catppuccin/spicetify` theme into `spicetify/Themes/catppuccin/`, symlinked via `mise`, and applied Mocha (`mise run spotify:theme`).
  - [x] **Remaining apps:** Tracked and symlinked `bat` (`~/.config/bat`), `btop` (`~/.config/btop`), `eza` (`~/.config/eza`), `nano` (`~/.config/nano`), `micro` (`~/.config/micro/{settings.json,colorschemes}`), `yazi` (`~/.config/yazi`), and Konsole (`konsole/Catppuccin-Mocha.colorscheme` + `Profile 1.profile`), alongside tracked VSCodium (`Catppuccin Mocha` theme & icons).
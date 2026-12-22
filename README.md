# .dotfiles

[![Catppuccin Mocha](https://img.shields.io/badge/Catppuccin-Mocha-cba6f7?logo=catppuccin&logoColor=cdd6f4&labelColor=1e1e2e)](https://catppuccin.com/)
[![mise](https://img.shields.io/badge/mise-dotfiles-89b4fa?logo=gnubash&logoColor=1e1e2e&labelColor=1e1e2e)](https://mise.jdx.dev/dotfiles.html)
[![Zsh](https://img.shields.io/badge/Zsh-a6e3a1?logo=zsh&logoColor=1e1e2e&labelColor=1e1e2e)](https://www.zsh.org/)
[![Starship](https://img.shields.io/badge/Starship-f5c2e7?logo=starship&logoColor=1e1e2e&labelColor=1e1e2e)](https://starship.rs/)
[![KDE Plasma 6](https://img.shields.io/badge/KDE%20Plasma-6-b4befe?logo=kde&logoColor=1e1e2e&labelColor=1e1e2e)](https://kde.org/plasma-desktop/)
[![License](https://img.shields.io/badge/License-MIT-94e2d5?labelColor=1e1e2e)](LICENSE)

Modular, cross-distro **Catppuccin Mocha** dotfiles managed declaratively with [`mise dotfiles`](https://mise.jdx.dev/dotfiles.html), [`fnox`](https://fnox.jdx.dev/) (`age`-encrypted secrets), and Bitwarden SSH Agent.

Built to work cleanly on both **CachyOS / Arch KDE Plasma 6 workstations** and **headless Linux servers** (tested in CI on Ubuntu, Arch Linux, Fedora, and **Rocky Linux 9**).

---

## Highlights

- **End-to-end Catppuccin Mocha:** GRUB boot menu, `plasma-login-manager` greeter + 5K wallpapers, custom frosted-glass KDE Plasma 6 theme (`n0va-glass`), Konsole, Tabby, Spicetify (Spotify), Thunderbird, VSCodium, Starship, Fastfetch, Zsh syntax highlighting, `fzf`, `bat`, `btop`, `eza`, `yazi`, `nano`, and `micro`.
- **Declarative `mise dotfiles`:** Single source of truth in [.config/mise/config.toml](.config/mise/config.toml) for global runtimes/CLIs, symlinks, Tera templates, `fnox` secrets, and versioned GUI config tracking (`mode = "track"`).
- **Encrypted secrets in Git (`fnox`):** `~/.ssh/config`, `~/.config/fastfetch/spotify.conf`, and `~/.config/tabby/config.yaml` are stored as X25519 `age` ciphertext in [fnox/config.toml](fnox/config.toml) — never in plaintext.
- **Headless & Rocky Linux safe:** [install.sh](install.sh) auto-detects headless/SSH environments (skipping KDE, Konsole, Spicetify, Spotify, and Tabby), handles Rocky 9's `curl-minimal` + EPEL cleanly, and works without `sudo` in root/container environments.

---

## Architecture

```text
.
├── .config/mise/config.toml       # Global mise tools, [dotfiles], bootstrap & tasks
├── .github/
│   ├── workflows/
│   │   ├── lint.yml               # ShellCheck & Biome CI
│   │   └── test.yml               # Cross-distro CI (Ubuntu, Arch, Fedora, Rocky Linux 9)
│   └── docs/ZSH.md                # Full Zsh alias & workflow cheatsheet
├── zsh/
│   ├── zshrc                      # Zsh core, history, standalone/OMZ plugins & yazi wrapper
│   ├── aliases.zsh                # Distro-agnostic aliases & interactive 'help' viewer
│   ├── paths.zsh                  # PATH & XDG exports
│   ├── init.zsh                   # Zoxide, Mise, Bitwarden SSH Agent, Starship & fzf Mocha
│   └── catppuccin_mocha-zsh-syntax-highlighting.zsh
├── fastfetch/
│   ├── config.jsonc               # Default Catppuccin Mocha fastfetch layout
│   ├── kitty.jsonc                # Kitty image protocol preset
│   ├── konsole.jsonc              # Konsole preset
│   ├── tabby.jsonc                # Tabby chafa preset
│   └── fetch_spotify.sh           # Desktop-only Spotify Web API now-playing + album art
├── fnox/
│   └── config.toml                # Age-encrypted files (spotify.conf, ssh/config, tabby)
├── git/
│   ├── gitconfig.tmpl             # Cross-OS Git Tera template (Linux / macOS / Windows)
│   ├── gitconfig-personal         # Personal identity & Bitwarden SSH signing key
│   ├── gitconfig-astralbot        # AstralBot identity & Bitwarden SSH signing key
│   └── allowed_signers            # Trusted SSH signing keys for commit verification
├── theme/
│   ├── desktoptheme/n0va-glass/   # Frosted-glass Plasma 6 Style (Catppuccin Mocha SVGs)
│   ├── color-schemes/             # N0vaGlassDark.colors (Mocha) & CatppuccinMochaBlue.colors
│   ├── aurorae/                   # n0va-glass & CatppuccinMocha-Modern window decorations
│   ├── look-and-feel/             # dev.n0va.glass & Catppuccin-Mocha-Blue global themes
│   ├── wallpapers/                # Curated 5K/4K Catppuccin Mocha wallpapers
│   ├── install.sh                 # Live Plasma 6 theme applier & systemd reloader
│   └── install-login.sh           # System-wide installer for plasma-login-manager
├── grub/
│   ├── themes/catppuccin-mocha/   # Catppuccin Mocha GRUB boot theme
│   └── install.sh                 # Installs theme & regenerates /boot/grub/grub.cfg
├── plymouth/
│   ├── themes/catppuccin-mocha/   # Catppuccin Mocha Plymouth boot splash
│   └── install.sh                 # Installs theme & rebuilds initramfs
├── spicetify/Themes/catppuccin/   # Official Catppuccin Mocha Spotify theme (+ slider fix)
├── thunderbird/
│   ├── extensions/                # catppuccin-mocha-blue Thunderbird XPI theme
│   └── install.sh                 # Installs XPI into local Thunderbird profile(s)
├── konsole/                       # Catppuccin-Mocha.colorscheme
├── plasma-env/kwin_vram.sh        # KWin Vulkan VRAM tweak (KWIN_DISABLE_VULKAN=1)
├── bat/                           # Catppuccin Mocha bat config & tmTheme
├── btop/                          # Catppuccin Mocha btop config & theme
├── eza/                           # Catppuccin Mocha eza theme.yml
├── micro/                         # Catppuccin Mocha micro settings & colorschemes
├── nano/                          # Catppuccin Mocha nanorc
├── yazi/                          # Catppuccin Mocha yazi flavor & theme.toml
├── starship.toml                  # Starship prompt (catppuccin_mocha palette)
└── install.sh                     # Cross-distro bootstrap script
```

---

## Quick Start

### Option A: Cross-Distro Bootstrap (`install.sh`) — Recommended

Works on Arch/CachyOS, Ubuntu/Debian, Fedora, **Rocky Linux 9**, openSUSE, Alpine, Void, and macOS:

```sh
git clone https://github.com/xosupernova/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
chmod +x install.sh
./install.sh
```

- On **headless / SSH machines** (e.g. Rocky Linux servers), only portable CLI, shell, editor, and Git dotfiles are deployed — desktop themes, Spotify, and GUI configs are skipped automatically.
- On **desktop workstations**, KDE Plasma, Konsole, and Spicetify themes are deployed as well.

### Option B: Direct via `mise bootstrap`

```sh
curl -fsSL https://mise.run | sh
mise bootstrap --from https://github.com/xosupernova/dotfiles.git \
  --from-dir ~/.dotfiles \
  --config-dir .config/mise
```

### Restoring Encrypted Secrets (`fnox`)

Copy your backed-up `age` private key to `~/.config/fnox/age.txt` (`chmod 600`), then run:

```sh
mise dot apply
```

This decrypts `~/.ssh/config`, `~/.config/fastfetch/spotify.conf`, and `~/.config/tabby/config.yaml` with `0600` permissions.

---

## `mise` Workflows & Tasks

Because `.config/mise/config.toml` is linked to `~/.config/mise/config.toml`, these tasks work from any directory:

| Command | Action |
| --- | --- |
| `mise dot status` (`mise run dot:status`) | Show status of all managed dotfiles & tracked GUI checkpoints |
| `mise dot diff` (`mise run dot:diff`) | Preview pending dotfile changes |
| `mise dot apply` (`mise run dot:apply`) | Deploy symlinks, render `~/.gitconfig`, and decrypt `fnox` files |
| `mise dot save` (`mise run dot:save`) | Checkpoint tracked GUI configs (VSCodium settings/snippets, Konsole) |
| `mise install` | Install global dev runtimes & CLIs (`node`, `python`, `rust`, `go`, `uv`, `gh`, `fnox`, etc.) |
| `mise run ssh:hosts` | List configured SSH host aliases from `~/.ssh/config` |
| `mise run ssh:edit` | Edit encrypted `~/.ssh/config` via `fnox` and redeploy |
| `mise run tabby:save` | Re-encrypt local Tabby `config.yaml` (Linux or Windows) into `fnox/config.toml` |
| `mise run tabby:apply-win` | Decrypt Tabby `config.yaml` to `%APPDATA%\Tabby\config.yaml` on Windows |
| `mise run theme:apply` | Apply `n0va-glass` Mocha Plasma Style, color scheme & reload `plasmashell` |
| `mise run theme:apply-global` | Apply full `dev.n0va.glass` Global Theme & panel layout |
| `mise run theme:install-login` | Install Mocha themes, cursors, wallpapers & monitor priority for `plasma-login-manager` |
| `mise run theme:cursors` | Download & install `catppuccin-mocha-{blue,dark}-cursors` to `~/.local/share/icons` |
| `mise run grub:install` | Install Catppuccin Mocha GRUB theme & regenerate `/boot/grub/grub.cfg` |
| `mise run plymouth:install` | Install Catppuccin Mocha Plymouth boot splash & rebuild initramfs |
| `mise run theme:folders` | Apply Catppuccin Mocha Blue folder icons to `Papirus-Dark` |
| `mise run spotify:theme` | Configure Spicetify for `spotify-launcher` and apply Catppuccin Mocha |
| `mise run thunderbird:theme` | Install `catppuccin-mocha-blue` XPI into local Thunderbird profile(s) |
| `mise run fetch:setup` | Configure Spotify Web API credentials for `fetch_spotify.sh` |
| `mise run desktop:setup` | Install Arch/CachyOS desktop extras (`spotify-launcher`, `spicetify-cli`, `syncthing`, `chafa`, `imagemagick`) |

---

## Catppuccin Mocha Coverage

| Layer | Components |
| --- | --- |
| **Boot & Login** | GRUB (`grub/themes/catppuccin-mocha`), Plymouth (`plymouth/themes/catppuccin-mocha`), `plasma-login-manager` (`theme/install-login.sh` + 5K Mocha wallpapers) |
| **Desktop (KDE Plasma 6)** | `n0va-glass` frosted-glass Plasma Style, `N0vaGlassDark` & `CatppuccinMochaBlue` color schemes, `Papirus-Dark` + Mocha Blue folders, Mocha CachyOS Start icon, Mocha cursors |
| **Terminals, Shell & Editors** | Konsole, Tabby (`fnox`), VSCodium (`mode = "track"`), `micro`, `nano`, Zsh syntax highlighting, Starship, Fastfetch (+ Spotify now-playing), `fzf`, `git-delta`, `bat`, `btop`, `eza`, `yazi` |
| **Desktop Apps** | Spotify (Spicetify Catppuccin Mocha Blue), Thunderbird (`catppuccin-mocha-blue` XPI) |

---

## Key Shell Aliases

Run `help` or `aliashelp` in any Zsh session for the full interactive cheatsheet (see also [.github/docs/ZSH.md](.github/docs/ZSH.md)):

| Command | Action |
| --- | --- |
| `update` | Smart system upgrade (auto-detects `pacman`, `dnf`, `apt`, `zypper`, `apk`, `brew`) |
| `paclean` | Cleans package manager cache and orphaned packages |
| `reload` | Reloads `~/.zshrc` in place |
| `zconf` | Opens main Zsh config in `$EDITOR` |
| `y` | Yazi file manager wrapper that `cd`s into the last directory on exit |
| `copypub` | Copies SSH public key to clipboard (Wayland / X11 / macOS) |
| `dots` / `dotpush` / `dotedit` | Git helpers & editor shortcut for `~/.dotfiles` |

> **Note:** Install a [Nerd Font](https://www.nerdfonts.com/) (e.g. `MesloLGS Nerd Font`, `JetBrainsMono Nerd Font`) in your terminal for Starship, Fastfetch, and `eza` icons.

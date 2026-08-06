# 🐚 Zsh Configuration Guide

This document breaks down the custom environment, aliases, and workflows integrated into this universal dotfiles setup.

---

## 🚀 Core Workflows

### 🛠️ Maintenance & System Updates

The system auto-detects your package manager (`pacman`, `dnf`, `apt`, `zypper`, `apk`, `xbps`, or `brew`) and routes commands accordingly.

| Command / Alias | Target Command | Description |
| --- | --- | --- |
| `update` | `sudo dnf update` / `pacman -Syu` / etc. | Distro-agnostic system & repository synchronization |
| `paclean` | `sudo dnf autoremove` / `pacman -Sc` | Cleans the package cache and unneeded dependencies |
| `reload` | `exec zsh` | Performs a clean shell environment reload |
| `zconf` | `${EDITOR:-nvim} ~/.config/zsh/zshrc` | Quick-edit the main Zsh configuration file |

### 📂 Smart Navigation (Zoxide)

We use **Zoxide** (`z`) as a smart alternative to standard `cd`. It tracks your most used directories over time.

* `cd <folder>`: Standard directory navigation.
* `z <fragment>`: Jump to any directory in history matching the search string.
* `zi`: Interactive directory jump using an `fzf` fuzzy finder list.

---

## 📦 Modern CLI Replacements

Legacy utilities are mapped to faster, colorized tools with sensible fallback aliases:

* **`ls` / `ll` / `la**`: Powered by `eza` (or `lsd`). Includes file icons, colors, and Git status support.
* **`cat`**: Powered by `bat`. Includes syntax highlighting, paging, and line numbers.
* **`find` / `fd**`: Powered by `fd-find` (`fd`). Automatically symlinked to `~/.local/bin/fd` on Debian/Ubuntu/Fedora systems.
* **`grep`**: Powered by `ripgrep` (`rg`). High-performance recursive searching.
* **`fetch`**: Displays system information using `fastfetch` with custom JSON configs (`~/.config/fastfetch/config.jsonc`).
* **`prompt`**: Rendered visually using **Starship** initialized via `eval "$(starship init zsh)"`.

---

## 🔧 Developer Tools & Shortcuts

### 🐙 Git Shortcuts

Speed up your version control workflow:

* `gs`: `git status`
* `ga`: `git add .`
* `gc "msg"`: `git commit -m "msg"`
* `gp`: `git push`
* `gl`: `git log --oneline --graph --decorate`

### 🏗️ Dotfiles Management

Manage this dotfiles repository from any directory:

* `dots`: Interactively access or edit your `~/.dotfiles` tree.
* `dotpush`: Stage, commit, and push config modifications directly to GitHub.
* `./install.sh`: Automated setup script that sanitizes line endings (`LF`), installs missing packages via native package managers, fetches Starship, and creates XDG-compliant symlinks.

### 🔑 Security & Utility Helpers

* `copypub`: Copies your `id_ed25519.pub` public SSH key to the clipboard.
* `myip`: Displays local interface IPv4 addresses and public IP info.
* `ports`: Lists active listening network sockets to isolate process conflicts.

---

## 🖥️ Terminal Specifics

### 🐱 Kitty

* `icat`: Display high-resolution images inline within the terminal buffer.
* `kssh`: SSH into remote servers while preserving Kitty terminal environment capabilities and terminfo.

### 🐚 Konsole

* `kprofile <name>`: Instantly open a new terminal window applying a target profile.
* `kedit`: Jump directly into Konsole layout configuration files for custom tweaks.

---

## 🏗️ Path Hierarchy (`$PATH`)

The `$PATH` variable is de-duplicated dynamically on shell initialization in this priority order:

1. `~/.local/bin` (Highest Priority — Local user binaries, Starship, and wrapper symlinks)
2. `pnpm` global binaries
3. `Mise` shims (Java / Python / Node versions)
4. System binaries (`/usr/local/bin`, `/usr/bin`, `/bin`)
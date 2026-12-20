#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XPI_SRC="${SCRIPT_DIR}/extensions/{f6d05f0c-39a8-5c4d-96dd-4852202a8244}.xpi"
TB_DIR="${HOME}/.thunderbird"

if [[ ! -f "$XPI_SRC" ]]; then
    echo "[ERROR] Thunderbird Catppuccin Mocha XPI not found: $XPI_SRC" >&2
    exit 1
fi

if [[ ! -d "$TB_DIR" ]]; then
    echo "[WARN] Thunderbird directory not found ($TB_DIR). Launch Thunderbird once to create a profile."
    exit 0
fi

installed=0
for profile_dir in "$TB_DIR"/*.default* "$TB_DIR"/Profiles/*.default*; do
    [[ -d "$profile_dir" ]] || continue
    mkdir -p "$profile_dir/extensions"
    cp "$XPI_SRC" "$profile_dir/extensions/"
    echo "[OK] Installed Catppuccin Mocha theme into $profile_dir/extensions/"
    installed=$((installed + 1))
done

if [[ "$installed" -eq 0 ]]; then
    echo "[WARN] No Thunderbird default profile found under $TB_DIR."
else
    echo "[INFO] Restart Thunderbird and enable 'catppuccin-mocha-blue' under Add-ons & Themes if not already active."
fi

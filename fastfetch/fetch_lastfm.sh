#!/usr/bin/env zsh
# shellcheck shell=zsh
# ==============================================================================
# DISTRO-AGNOSTIC LAST.FM & FASTFETCH DISPLAY SCRIPT
# ==============================================================================

# ------------------------------------------------------------------------------
# 0. INITIALIZATION & ENVIRONMENT SETUP (INIT)
# ------------------------------------------------------------------------------
init() {
    DOTFILES_DIR="$HOME/.dotfiles"
    if [[ ! -d "$DOTFILES_DIR" ]] && [[ -d "${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles" ]]; then
        DOTFILES_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles"
    fi

    FASTFETCH_DIR="$DOTFILES_DIR/fastfetch"
    CRED_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/lastfm.conf"
    TMP_DIR="${XDG_RUNTIME_DIR:-/tmp}/fastfetch_lastfm"

    mkdir -p "$FASTFETCH_DIR" "$(dirname "$CRED_FILE")" "$TMP_DIR"
    rm -rf "$TMP_DIR"/*(N) 2>/dev/null

    local missing_deps=()
    for cmd in fastfetch curl jq; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing_deps+=("$cmd")
        fi
    done

    if (( ${#missing_deps[@]} > 0 )); then
        printf "\033[0;31m[Error]\033[0m Missing required dependencies: %s\n" "${missing_deps[*]}"
        exec fastfetch 2>/dev/null || exit 1
    fi

    if [[ "$TERM" == "xterm-kitty" ]] || [[ -n "$KITTY_WINDOW_ID" ]]; then
        TERM_TYPE="kitty"
    elif command -v chafa >/dev/null 2>&1; then
        TERM_TYPE="chafa"
    else
        TERM_TYPE="auto"
    fi

    CONFIG_PATH="$FASTFETCH_DIR/config.jsonc"
}

init

# ------------------------------------------------------------------------------
# 1. CHECK / PROMPT CREDENTIALS
# ------------------------------------------------------------------------------
if [[ -f "$CRED_FILE" ]]; then
    source "$CRED_FILE"
fi

if [[ -z "$LASTFM_USER" ]] || [[ -z "$LASTFM_API_KEY" ]]; then
    printf "\033[0;34m[Last.fm Setup]\033[0m Enter your Last.fm Username: "
    read -r LASTFM_USER
    printf "\033[0;34m[Last.fm Setup]\033[0m Enter your Last.fm API Key: "
    read -r LASTFM_API_KEY

    cat <<EOF > "$CRED_FILE"
LASTFM_USER="$LASTFM_USER"
LASTFM_API_KEY="$LASTFM_API_KEY"
EOF
    chmod 600 "$CRED_FILE"
    printf "\033[0;32m[OK]\033[0m Credentials saved to %s\n\n" "$CRED_FILE"
fi

# ------------------------------------------------------------------------------
# 2. QUERY LAST.FM & ITUNES APIs
# ------------------------------------------------------------------------------
RESPONSE=$(curl -s --max-time 3 "https://ws.audioscrobbler.com/2.0/?method=user.getrecenttracks&user=${LASTFM_USER}&api_key=${LASTFM_API_KEY}&format=json&limit=1" 2>/dev/null)

IS_NOW_PLAYING=$(echo "$RESPONSE" | jq -r '.recenttracks.track[0]["@attr"].nowplaying' 2>/dev/null)

if [[ "$IS_NOW_PLAYING" == "true" ]]; then
    RAW_ARTIST=$(echo "$RESPONSE" | jq -r '.recenttracks.track[0].artist["#text"]' 2>/dev/null)
    RAW_TRACK=$(echo "$RESPONSE" | jq -r '.recenttracks.track[0].name' 2>/dev/null)
    
    NOW_PLAYING_STR=$(echo "$RAW_ARTIST - $RAW_TRACK" | sed 's/"/\\"/g')

    # Clean track title and artist for iTunes search
    CLEAN_TRACK=$(echo "$RAW_TRACK" | sed -E 's/\(.*\)//g; s/\[.*\]//g; s/-.*//g' | xargs)
    CLEAN_ARTIST=$(echo "$RAW_ARTIST" | sed -E 's/&.*//g' | xargs)

    SEARCH_QUERY=$(echo "$CLEAN_ARTIST $CLEAN_TRACK" | jq -sRr @uri)
    ITUNES_RESP=$(curl -s --max-time 3 "https://itunes.apple.com/search?term=${SEARCH_QUERY}&entity=song&limit=5" 2>/dev/null)
    
    # Verify artist match in top 5 iTunes results to prevent Usher/famous-artist collisions
    ART_URL=$(echo "$ITUNES_RESP" | jq -r --arg artist "$RAW_ARTIST" --arg clean_artist "$CLEAN_ARTIST" '
      .results[]? | 
      select(
        (.artistName | ascii_downcase | contains($artist | ascii_downcase)) or
        (.artistName | ascii_downcase | contains($clean_artist | ascii_downcase))
      ) | 
      .artworkUrl100
    ' 2>/dev/null | head -n1 | sed 's/100x100bb/600x600bb/g')

    # Fallback to direct Last.fm image if iTunes returned the wrong artist or no match
    if [[ -z "$ART_URL" ]] || [[ "$ART_URL" == "null" ]]; then
        LFM_URL=$(echo "$RESPONSE" | jq -r '.recenttracks.track[0].image[] | select(.["#text"] != "") | .["#text"]' | tail -n1)
        # Avoid Last.fm default star placeholder hash
        if [[ "$LFM_URL" != *"2a96cbd8b46e442fc41c2b86b821562f"* ]]; then
            ART_URL="$LFM_URL"
        fi
    fi

    TIMESTAMP=$(date +%s)
    CURRENT_COVER="$TMP_DIR/cover_$TIMESTAMP.jpg"
    CHAFA_RAW="$TMP_DIR/cover_raw.txt"
    RUNTIME_CONFIG="$TMP_DIR/runtime_config.json"

    HAS_COVER=false
    if [[ -n "$ART_URL" ]] && [[ "$ART_URL" != "null" ]]; then
        curl -s --max-time 3 "$ART_URL" -o "$CURRENT_COVER" 2>/dev/null
        if [[ -s "$CURRENT_COVER" ]]; then
            HAS_COVER=true
            if command -v chafa >/dev/null 2>&1; then
                chafa "$CURRENT_COVER" --size 34x17 > "$CHAFA_RAW" 2>/dev/null
            fi
        fi
    fi

    # Build dynamic runtime config
    cat <<EOF > "$RUNTIME_CONFIG"
{
    "\$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
    "display": {
        "separator": " : ",
        "color": "green"
    },
    "modules": [
        "title",
        "separator",
        {
            "type": "custom",
            "key": "󰓇 Playing",
            "keyColor": "green",
            "format": "$NOW_PLAYING_STR"
        },
        "break",
        { "type": "host", "key": "󰌢 ", "keyColor": "green" },
        { "type": "os", "key": " ", "keyColor": "green" },
        { "type": "kernel", "key": "󰒋 ", "keyColor": "green" },
        { "type": "uptime", "key": "󰔟 ", "keyColor": "green" },
        { "type": "packages", "key": "󰏗 ", "keyColor": "green" },
        { "type": "shell", "key": "󰞷 ", "keyColor": "green" },
        { "type": "terminal", "key": "󰆍 ", "keyColor": "green" },
        { "type": "cpu", "key": "󰻠 ", "keyColor": "green" },
        { "type": "gpu", "key": "󰢮 ", "keyColor": "green" },
        { "type": "memory", "key": "󰍛 ", "keyColor": "green" }
    ]
}
EOF

    if [[ "$HAS_COVER" == true ]] && [[ -s "$CHAFA_RAW" ]]; then
        fastfetch -c "$RUNTIME_CONFIG" --logo-type raw --logo "$CHAFA_RAW" --logo-width 34 --logo-height 17
    elif [[ "$HAS_COVER" == true ]] && [[ "$TERM_TYPE" == "kitty" ]]; then
        fastfetch -c "$RUNTIME_CONFIG" --logo-type kitty --logo "$CURRENT_COVER" --logo-width 34 --logo-height 17
    else
        fastfetch -c "$RUNTIME_CONFIG"
    fi
    exit 0
fi

# Fallback when nothing is scrobbling
if [[ -f "$CONFIG_PATH" ]]; then
    fastfetch -c "$CONFIG_PATH"
else
    fastfetch
fi
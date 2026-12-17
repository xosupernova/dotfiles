#!/usr/bin/env zsh
# shellcheck shell=zsh
# ==============================================================================
# DISTRO-AGNOSTIC SPOTIFY WEB API & FASTFETCH DISPLAY SCRIPT
# ==============================================================================

# ------------------------------------------------------------------------------
# 0. INITIALIZATION & ENVIRONMENT SETUP
# ------------------------------------------------------------------------------
init() {
    DOTFILES_DIR="$HOME/.dotfiles"
    if [[ ! -d "$DOTFILES_DIR" ]] && [[ -d "${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles" ]]; then
        DOTFILES_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles"
    fi

    FASTFETCH_DIR="$DOTFILES_DIR/fastfetch"
    CRED_FILE="${XDG_CONFIG_HOME:-$HOME/.config}/fastfetch/spotify.conf"
    CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/fastfetch"
    TOKEN_CACHE="$CACHE_DIR/spotify_token.cache"
    TMP_DIR="${XDG_RUNTIME_DIR:-/tmp}/fastfetch_spotify_${UID:-$(id -u)}"

    mkdir -p "$FASTFETCH_DIR" "$(dirname "$CRED_FILE")" "$CACHE_DIR" "$TMP_DIR"
    chmod 700 "$CACHE_DIR" "$TMP_DIR" 2>/dev/null || true
    rm -rf "$TMP_DIR"/*(N) 2>/dev/null

    local missing_deps=()
    local cmd
    for cmd in fastfetch curl jq base64; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing_deps+=("$cmd")
        fi
    done

    if (( ${#missing_deps[@]} > 0 )); then
        printf "\033[0;31m[Error]\033[0m Missing required dependencies: %s\n" "${missing_deps[*]}"
        exec fastfetch 2>/dev/null || exit 1
    fi

    if [[ "$TERM" == "xterm-kitty" ]] || [[ -n "$KITTY_WINDOW_ID" ]] || \
       [[ "$TERM" == "xterm-ghostty" ]] || [[ -n "$GHOSTTY_RESOURCES_DIR" ]] || \
       [[ -n "$KONSOLE_VERSION" ]]; then
        TERM_TYPE="kitty"
    elif [[ "${TERM_PROGRAM:-}" == "vscode" ]]; then
        TERM_TYPE="iterm"
    elif command -v chafa >/dev/null 2>&1; then
        TERM_TYPE="chafa"
    else
        TERM_TYPE="auto"
    fi

    CONFIG_PATH="$FASTFETCH_DIR/config.jsonc"
}

is_desktop_env() {
    # Never run Spotify integration over SSH or in headless sessions
    if [[ -n "${SSH_CONNECTION:-}" ]] || [[ -n "${SSH_TTY:-}" ]]; then
        return 1
    fi

    [[ -n "${WAYLAND_DISPLAY:-}" ]] || [[ -n "${DISPLAY:-}" ]] || \
    [[ -n "${XDG_CURRENT_DESKTOP:-}" ]] || [[ -n "${DESKTOP_SESSION:-}" ]] || \
    [[ "${OSTYPE:-}" == darwin* ]]
}

run_fallback() {
    if [[ -f "$CONFIG_PATH" ]]; then
        fastfetch -c "$CONFIG_PATH"
    else
        fastfetch
    fi
    exit 0
}

save_credentials() {
    (
        umask 077
        cat <<EOF > "$CRED_FILE"
SPOTIFY_CLIENT_ID="$SPOTIFY_CLIENT_ID"
SPOTIFY_CLIENT_SECRET="$SPOTIFY_CLIENT_SECRET"
SPOTIFY_REFRESH_TOKEN="$SPOTIFY_REFRESH_TOKEN"
EOF
    )
    chmod 600 "$CRED_FILE" 2>/dev/null || true
}

prompt_credentials() {
    if [[ ! -t 0 ]]; then
        run_fallback
    fi

    printf "\033[0;32m[Spotify Setup]\033[0m Enter your Spotify Client ID: "
    read -r SPOTIFY_CLIENT_ID
    printf "\033[0;32m[Spotify Setup]\033[0m Enter your Spotify Client Secret (hidden): "
    read -rs SPOTIFY_CLIENT_SECRET
    printf "\n"
    printf "\033[0;32m[Spotify Setup]\033[0m Enter your Spotify Refresh Token (hidden): "
    read -rs SPOTIFY_REFRESH_TOKEN
    printf "\n"

    SPOTIFY_CLIENT_ID=$(printf '%s' "$SPOTIFY_CLIENT_ID" | tr -d '[:space:]')
    SPOTIFY_CLIENT_SECRET=$(printf '%s' "$SPOTIFY_CLIENT_SECRET" | tr -d '[:space:]')
    SPOTIFY_REFRESH_TOKEN=$(printf '%s' "$SPOTIFY_REFRESH_TOKEN" | tr -d '[:space:]')

    if [[ -z "$SPOTIFY_CLIENT_ID" ]] || [[ -z "$SPOTIFY_CLIENT_SECRET" ]] || [[ -z "$SPOTIFY_REFRESH_TOKEN" ]]; then
        printf "\033[0;31m[Spotify Setup]\033[0m Incomplete credentials; skipping setup.\n\n"
        run_fallback
    fi

    save_credentials
    rm -f "$TOKEN_CACHE" 2>/dev/null
    printf "\033[0;32m[OK]\033[0m Credentials saved to %s\n\n" "$CRED_FILE"
}

refresh_access_token() {
    local auth_b64 token_resp_file http_code expires_in now new_refresh
    auth_b64=$(printf '%s:%s' "$SPOTIFY_CLIENT_ID" "$SPOTIFY_CLIENT_SECRET" | base64 | tr -d '\r\n')
    token_resp_file="$TMP_DIR/token.json"

    http_code=$(curl -s --max-time 3 -o "$token_resp_file" -w "%{http_code}" \
        -X POST "https://accounts.spotify.com/api/token" \
        -H "Authorization: Basic ${auth_b64}" \
        -H "Content-Type: application/x-www-form-urlencoded" \
        --data-urlencode "grant_type=refresh_token" \
        --data-urlencode "refresh_token=${SPOTIFY_REFRESH_TOKEN}" 2>/dev/null)

    if [[ "$http_code" != "200" ]] || [[ ! -s "$token_resp_file" ]]; then
        return 1
    fi

    ACCESS_TOKEN=$(jq -r '.access_token // empty' "$token_resp_file" 2>/dev/null)
    expires_in=$(jq -r '.expires_in // 3600' "$token_resp_file" 2>/dev/null)
    new_refresh=$(jq -r '.refresh_token // empty' "$token_resp_file" 2>/dev/null)

    if [[ -z "$ACCESS_TOKEN" ]]; then
        return 1
    fi

    # Persist rotated refresh token if Spotify returns a new one
    if [[ -n "$new_refresh" ]] && [[ "$new_refresh" != "$SPOTIFY_REFRESH_TOKEN" ]]; then
        SPOTIFY_REFRESH_TOKEN="$new_refresh"
        save_credentials
    fi

    now=$(date +%s)
    if [[ ! "$expires_in" == <-> ]]; then
        expires_in=3600
    fi
    TOKEN_EXPIRES_AT=$(( now + expires_in - 60 ))

    (
        umask 077
        cat <<EOF > "$TOKEN_CACHE"
ACCESS_TOKEN="$ACCESS_TOKEN"
TOKEN_EXPIRES_AT=$TOKEN_EXPIRES_AT
EOF
    )
    chmod 600 "$TOKEN_CACHE" 2>/dev/null || true
    return 0
}

get_access_token() {
    local now
    now=$(date +%s)
    ACCESS_TOKEN=""
    TOKEN_EXPIRES_AT=0

    if [[ -f "$TOKEN_CACHE" ]]; then
        # shellcheck source=/dev/null
        source "$TOKEN_CACHE" 2>/dev/null || true
    fi

    if [[ -n "$ACCESS_TOKEN" ]] && [[ "$TOKEN_EXPIRES_AT" == <-> ]] && (( now < TOKEN_EXPIRES_AT )); then
        return 0
    fi

    refresh_access_token
}

fetch_currently_playing() {
    local out_file="$1"
    curl -s --max-time 3 -o "$out_file" -w "%{http_code}" \
        -H "Authorization: Bearer ${ACCESS_TOKEN}" \
        "https://api.spotify.com/v1/me/player/currently-playing?additional_types=track,episode" 2>/dev/null
}

# ------------------------------------------------------------------------------
# MAIN EXECUTION
# ------------------------------------------------------------------------------
init

if [[ "${1:-}" == "--setup" ]]; then
    prompt_credentials
else
    if ! is_desktop_env; then
        run_fallback
    fi

    if [[ -f "$CRED_FILE" ]]; then
        # shellcheck source=/dev/null
        source "$CRED_FILE"
    elif [[ -f "$FASTFETCH_DIR/spotify.conf" ]]; then
        # shellcheck source=/dev/null
        source "$FASTFETCH_DIR/spotify.conf"
    fi

    if [[ -z "${SPOTIFY_CLIENT_ID:-}" ]] || [[ -z "${SPOTIFY_CLIENT_SECRET:-}" ]] || [[ -z "${SPOTIFY_REFRESH_TOKEN:-}" ]]; then
        prompt_credentials
    fi
fi

# ------------------------------------------------------------------------------
# 1. AUTHENTICATE & QUERY SPOTIFY WEB API
# ------------------------------------------------------------------------------
if ! get_access_token; then
    run_fallback
fi

NOW_PLAYING_FILE="$TMP_DIR/now_playing.json"
HTTP_CODE=$(fetch_currently_playing "$NOW_PLAYING_FILE")

# Retry once with a fresh token if the cached token was rejected
if [[ "$HTTP_CODE" == "401" ]]; then
    rm -f "$TOKEN_CACHE" 2>/dev/null
    if refresh_access_token; then
        HTTP_CODE=$(fetch_currently_playing "$NOW_PLAYING_FILE")
    else
        run_fallback
    fi
fi

# 204 = nothing playing; any non-200 = error or unavailable
if [[ "$HTTP_CODE" != "200" ]] || [[ ! -s "$NOW_PLAYING_FILE" ]]; then
    run_fallback
fi

IS_PLAYING=$(jq -r '.is_playing // false' "$NOW_PLAYING_FILE" 2>/dev/null)
if [[ "$IS_PLAYING" != "true" ]]; then
    run_fallback
fi

PLAYING_TYPE=$(jq -r '.currently_playing_type // ""' "$NOW_PLAYING_FILE" 2>/dev/null)
RAW_ARTIST=""
RAW_TRACK=""
ART_URL=""

if [[ "$PLAYING_TYPE" == "track" ]]; then
    RAW_ARTIST=$(jq -r '[.item.artists[]?.name] | join(", ")' "$NOW_PLAYING_FILE" 2>/dev/null)
    RAW_TRACK=$(jq -r '.item.name // empty' "$NOW_PLAYING_FILE" 2>/dev/null)
    ART_URL=$(jq -r '.item.album.images[0].url // empty' "$NOW_PLAYING_FILE" 2>/dev/null)
elif [[ "$PLAYING_TYPE" == "episode" ]]; then
    RAW_ARTIST=$(jq -r '.item.show.name // empty' "$NOW_PLAYING_FILE" 2>/dev/null)
    RAW_TRACK=$(jq -r '.item.name // empty' "$NOW_PLAYING_FILE" 2>/dev/null)
    ART_URL=$(jq -r '.item.images[0].url // .item.show.images[0].url // empty' "$NOW_PLAYING_FILE" 2>/dev/null)
else
    run_fallback
fi

if [[ -z "$RAW_TRACK" ]]; then
    run_fallback
fi

if [[ -n "$RAW_ARTIST" ]]; then
    NOW_PLAYING_STR="${RAW_ARTIST} - ${RAW_TRACK}"
else
    NOW_PLAYING_STR="${RAW_TRACK}"
fi

# ------------------------------------------------------------------------------
# 2. DOWNLOAD ALBUM ART & RENDER FASTFETCH
# ------------------------------------------------------------------------------
TIMESTAMP=$(date +%s)
CURRENT_COVER="$TMP_DIR/cover_${TIMESTAMP}.jpg"
CHAFA_RAW="$TMP_DIR/cover_raw.txt"
RUNTIME_CONFIG="$TMP_DIR/runtime_config.json"

HAS_COVER=false
if [[ -n "$ART_URL" ]]; then
    curl -s --max-time 3 "$ART_URL" -o "$CURRENT_COVER" 2>/dev/null
    if [[ -s "$CURRENT_COVER" ]]; then
        HAS_COVER=true
        if [[ "$TERM_TYPE" == "chafa" ]] && command -v chafa >/dev/null 2>&1; then
            chafa "$CURRENT_COVER" --size 34x17 > "$CHAFA_RAW" 2>/dev/null
        fi
    fi
fi

# Build dynamic runtime config safely with jq
jq -n --arg playing "$NOW_PLAYING_STR" '{
    "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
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
            "format": $playing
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
}' > "$RUNTIME_CONFIG"

if [[ "$HAS_COVER" == true ]] && [[ "$TERM_TYPE" == "kitty" ]]; then
    fastfetch -c "$RUNTIME_CONFIG" --logo-type kitty --logo "$CURRENT_COVER" --logo-width 34 --logo-height 17
elif [[ "$HAS_COVER" == true ]] && [[ "$TERM_TYPE" == "iterm" ]]; then
    fastfetch -c "$RUNTIME_CONFIG" --logo-type iterm --logo "$CURRENT_COVER" --logo-width 34 --logo-height 17
elif [[ "$HAS_COVER" == true ]] && [[ -s "$CHAFA_RAW" ]]; then
    fastfetch -c "$RUNTIME_CONFIG" --logo-type raw --logo "$CHAFA_RAW" --logo-width 34 --logo-height 17
else
    fastfetch -c "$RUNTIME_CONFIG"
fi

#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

PID_FILE=".ra2-bot.pid"
ENV_FILE=".env"
REQUIRED_ENV=(
    "SERVER_URL"
    "CLIENT_URL"
    "ONLINE_BOT_NAME"
    "ONLINE_BOT_PASSWORD"
    "PLAYER_NAME"
    "MIX_DIR"
)

pause() {
    echo
    read -r -p "Press Return to close this window..."
}

fail() {
    echo
    echo "Error: $1"
    pause
    exit 1
}

info() {
    echo
    echo "$1"
}

validate_command() {
    command -v "$1" >/dev/null 2>&1 || fail "$2"
}

validate_repo_files() {
    [ -f "package.json" ] || fail "package.json was not found. Keep Start_RA2_Bot.command in the bot folder."
    [ -f "package-lock.json" ] || fail "package-lock.json was not found. The dependency lockfile is required."
    [ -f "src/main.ts" ] || fail "src/main.ts was not found. The bot source files are incomplete."
}

load_env() {
    [ -f "$ENV_FILE" ] || fail "Missing .env. Double-click Setup_RA2_Bot.command first."
    set -a
    # shellcheck disable=SC1090
    source "$ENV_FILE"
    set +a
}

is_placeholder() {
    case "$1" in
        ""|username_of_your_bot|password_of_your_bot|username_of_human_account|"/path/to/Red Alert 2 folder")
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

validate_env() {
    local key value
    for key in "${REQUIRED_ENV[@]}"; do
        value="${!key:-}"
        if is_placeholder "$value"; then
            fail "$key is missing or still has a placeholder value. Run Setup_RA2_Bot.command again."
        fi
    done

    [[ "$SERVER_URL" =~ ^wss?:// ]] || fail "SERVER_URL must start with ws:// or wss://."
    [[ "$CLIENT_URL" =~ ^https?:// ]] || fail "CLIENT_URL must start with http:// or https://."
    [ -d "$MIX_DIR" ] || fail "MIX_DIR does not exist: $MIX_DIR"

    if [ -z "$(find "$MIX_DIR" -maxdepth 2 -iname "*.mix" -print -quit)" ]; then
        fail "MIX_DIR does not contain any .mix files. Choose your Red Alert 2 / Yuri's Revenge game folder."
    fi

    if [ "$ONLINE_BOT_NAME" = "$PLAYER_NAME" ]; then
        fail "The bot username and human username must be two different ChronoDivide accounts."
    fi
}

validate_node() {
    validate_command node "Node.js was not found. Install Node.js 14, then try again."
    validate_command npm "npm was not found. Install Node.js 14, then try again."

    local major
    major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || true)"
    if [ "$major" != "14" ]; then
        fail "This bot requires Node.js 14. Detected Node.js $(node -v 2>/dev/null || echo unknown)."
    fi
}

install_dependencies_if_needed() {
    if [ ! -d "node_modules" ]; then
        info "Installing bot dependencies. This may take a few minutes the first time."
        npm install || fail "Dependency install failed. Check your internet connection and try again."
    fi
}

build_if_needed() {
    local needs_build=0
    if [ ! -f "dist/main.js" ]; then
        needs_build=1
    else
        while IFS= read -r src_file; do
            if [ "$src_file" -nt "dist/main.js" ]; then
                needs_build=1
                break
            fi
        done < <(find src -type f -name "*.ts")
    fi

    if [ "$needs_build" -eq 1 ]; then
        info "Building the bot."
        npm run build || fail "Build failed. The bot could not be started."
    fi
}

open_browser_client() {
    info "Opening the ChronoDivide browser client."
    open "$CLIENT_URL" || echo "Could not open the browser automatically. Open this URL manually: $CLIENT_URL"
}

run_bot() {
    echo "$$" > "$PID_FILE"
    trap 'rm -f "$PID_FILE"' EXIT

    export ONLINE_MATCH=1

    echo
    echo "The browser is open. Log in as: $PLAYER_NAME"
    echo "The bot will print a match link when it is ready."
    echo "If the bot asks you to press ENTER, make sure the browser is logged in first, then press Return here."
    echo
    echo "Starting online bot as: $ONLINE_BOT_NAME"
    echo "Server: $SERVER_URL"
    echo

    set +e
    npm start 2>&1 | while IFS= read -r line; do
        echo "$line"
        if [[ "$line" =~ https?://[^[:space:]]+#/game/[^[:space:]]+ ]]; then
            match_url="${BASH_REMATCH[0]}"
            echo "Opening match link: $match_url"
            open "$match_url" >/dev/null 2>&1 || true
        fi
    done

    local status=${PIPESTATUS[0]}
    set -e
    if [ "$status" -ne 0 ]; then
        fail "The bot stopped with an error."
    fi
}

validate_repo_files
validate_node
load_env
validate_env
install_dependencies_if_needed
build_if_needed
open_browser_client
run_bot

echo
echo "The bot has stopped."
pause

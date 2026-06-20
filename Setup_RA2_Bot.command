#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

ENV_FILE=".env"
TEMPLATE_FILE=".env.template"

pause() {
    echo
    read -r -p "Press Return to close this window..."
}

clean_path() {
    local value="$1"
    value="${value%$'\r'}"
    value="${value#\"}"
    value="${value%\"}"
    value="${value#\'}"
    value="${value%\'}"
    value="${value//\\ / }"
    printf "%s" "$value"
}

quote_env() {
    local value="$1"
    value="${value//\\/\\\\}"
    value="${value//\"/\\\"}"
    value="${value//\$/\\$}"
    value="${value//\`/\\\`}"
    printf '"%s"' "$value"
}

prompt_default() {
    local label="$1"
    local default="$2"
    local value
    read -r -p "$label [$default]: " value
    if [ -z "$value" ]; then
        value="$default"
    fi
    printf "%s" "$value"
}

echo "Red Alert 2 ChronoDivide Bot Setup"
echo "This creates a private .env file on this Mac. It is ignored by Git."
echo

if [ -f "$ENV_FILE" ]; then
    read -r -p ".env already exists. Replace it? Type YES to replace: " replace
    if [ "$replace" != "YES" ]; then
        echo "Setup cancelled. Existing .env was not changed."
        pause
        exit 0
    fi
fi

read -r -p "Bot ChronoDivide username: " bot_name
while [ -z "$bot_name" ]; do
    read -r -p "Bot username is required: " bot_name
done

read -r -s -p "Bot ChronoDivide password: " bot_password
echo
while [ -z "$bot_password" ]; do
    read -r -s -p "Bot password is required: " bot_password
    echo
done

read -r -p "Your human ChronoDivide username: " player_name
while [ -z "$player_name" ]; do
    read -r -p "Human username is required: " player_name
done

server_url="$(prompt_default "Server URL" "wss://gserv-sea1.chronodivide.com")"
client_url="$(prompt_default "Browser client URL" "https://game.chronodivide.com/")"

echo
echo "Enter the folder containing your Red Alert 2 .mix files."
echo "Tip: you can drag the folder from Finder into this window."
read -r -p "Red Alert 2 folder: " mix_dir_raw
mix_dir="$(clean_path "$mix_dir_raw")"
while [ ! -d "$mix_dir" ]; do
    echo "That folder was not found."
    read -r -p "Red Alert 2 folder: " mix_dir_raw
    mix_dir="$(clean_path "$mix_dir_raw")"
done

if [ -z "$(find "$mix_dir" -maxdepth 2 -iname "*.mix" -print -quit)" ]; then
    echo
    echo "Warning: no .mix files were found in that folder."
    echo "The bot needs original Red Alert 2 / Yuri's Revenge asset files."
    read -r -p "Use this folder anyway? Type YES to continue: " continue_anyway
    if [ "$continue_anyway" != "YES" ]; then
        echo "Setup cancelled."
        pause
        exit 1
    fi
fi

umask 077
{
    echo "# Private local configuration. Do not commit this file."
    echo "# Created by Setup_RA2_Bot.command."
    echo "SERVER_URL=$(quote_env "$server_url")"
    echo "CLIENT_URL=$(quote_env "$client_url")"
    echo "ONLINE_BOT_NAME=$(quote_env "$bot_name")"
    echo "ONLINE_BOT_PASSWORD=$(quote_env "$bot_password")"
    echo "PLAYER_NAME=$(quote_env "$player_name")"
    echo "MIX_DIR=$(quote_env "$mix_dir")"
} > "$ENV_FILE"

chmod 600 "$ENV_FILE"

echo
echo "Setup complete."
echo "Next time, double-click Start_RA2_Bot.command."
echo "Reference template: $TEMPLATE_FILE"
pause

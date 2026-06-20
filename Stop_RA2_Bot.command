#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

PID_FILE=".ra2-bot.pid"

pause() {
    echo
    read -r -p "Press Return to close this window..."
}

collect_children() {
    local parent="$1"
    local child
    pgrep -P "$parent" 2>/dev/null | while IFS= read -r child; do
        collect_children "$child"
        echo "$child"
    done
}

if [ ! -f "$PID_FILE" ]; then
    echo "No running bot was found."
    echo "If the bot is still open, close its Terminal window."
    pause
    exit 0
fi

root_pid="$(cat "$PID_FILE" 2>/dev/null || true)"
if [ -z "$root_pid" ] || ! kill -0 "$root_pid" 2>/dev/null; then
    rm -f "$PID_FILE"
    echo "The saved bot process is no longer running."
    pause
    exit 0
fi

echo "Stopping the RA2 bot..."

children="$(collect_children "$root_pid" || true)"
if [ -n "$children" ]; then
    echo "$children" | xargs kill -TERM 2>/dev/null || true
fi
kill -TERM "$root_pid" 2>/dev/null || true

sleep 2

if kill -0 "$root_pid" 2>/dev/null; then
    if [ -n "$children" ]; then
        echo "$children" | xargs kill -KILL 2>/dev/null || true
    fi
    kill -KILL "$root_pid" 2>/dev/null || true
fi

rm -f "$PID_FILE"
echo "Bot stopped."
pause

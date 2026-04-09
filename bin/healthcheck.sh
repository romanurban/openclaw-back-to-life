#!/bin/bash
# OpenClaw Health Monitor
# Automatically restarts OpenClaw gateway if it goes down
# Designed to run via launchd (macOS) or cron

# Configuration
GATEWAY_PORT="${GATEWAY_PORT:-18789}"
LOG_FILE="${LOG_FILE:-/tmp/openclaw-health.log}"
BOT_TOKEN="${BOT_TOKEN:-}"
CHAT_ID="${CHAT_ID:-}"

# Set PATH for launchd (which has minimal environment)
export PATH="/usr/local/bin:/usr/bin:/bin:/opt/homebrew/bin:/usr/bin:/bin"

is_alive() {
    # Check if gateway is responding
    curl -s --max-time 5 "http://127.0.0.1:$GATEWAY_PORT/" | grep -q "openclaw\|OpenClaw\|<!DOCTYPE" && return 0
    curl -s --max-time 5 -o /dev/null -w "%{http_code}" "http://127.0.0.1:$GATEWAY_PORT/" | grep -qE "^2[0-9]{2}" && return 0
    return 1
}

restart_gateway() {
    [[ -n "$LOG_FILE" ]] && echo "$(date '+%Y-%m-%d %H:%M:%S') DOWN - restarting..." >> "$LOG_FILE"
    
    # Use openclaw command to restart
    /usr/local/bin/openclaw gateway restart >> "$LOG_FILE" 2>&1
    sleep 15

    if is_alive; then
        [[ -n "$LOG_FILE" ]] && echo "$(date '+%Y-%m-%d %H:%M:%S') RESTORED" >> "$LOG_FILE"
        [[ -n "$BOT_TOKEN" && -n "$CHAT_ID" ]] && curl -s "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
            -d "chat_id=$CHAT_ID" \
            -d "text=🔄 OpenClaw restarted automatically" \
            > /dev/null 2>&1
        return 0
    fi

    # Try kill + wait for launchd to restart
    [[ -n "$LOG_FILE" ]] && echo "$(date '+%Y-%m-%d %H:%M:%S') Still down - trying kill..." >> "$LOG_FILE"
    pkill -f "openclaw.*gateway" 2>/dev/null
    sleep 20

    if is_alive; then
        [[ -n "$LOG_FILE" ]] && echo "$(date '+%Y-%m-%d %H:%M:%S') RESTORED via kill" >> "$LOG_FILE"
        [[ -n "$BOT_TOKEN" && -n "$CHAT_ID" ]] && curl -s "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
            -d "chat_id=$CHAT_ID" \
            -d "text=🔄 OpenClaw restarted (kill+launchd)" \
            > /dev/null 2>&1
        return 0
    fi

    [[ -n "$LOG_FILE" ]] && echo "$(date '+%Y-%m-%d %H:%M:%S') FAILED" >> "$LOG_FILE"
    [[ -n "$BOT_TOKEN" && -n "$CHAT_ID" ]] && curl -s "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" \
        -d "chat_id=$CHAT_ID" \
        -d "text=⚠️ OpenClaw recovery failed - manual intervention needed" \
        > /dev/null 2>&1
    return 1
}

# Healthcheck mode
if [[ "${1:-}" == "check" ]]; then
    [[ -n "$LOG_FILE" ]] && echo "$(date '+%Y-%m-%d %H:%M:%S') Healthcheck" >> "$LOG_FILE"
    if is_alive; then
        [[ -n "$LOG_FILE" ]] && echo "$(date '+%Y-%m-%d %H:%M:%S') OK" >> "$LOG_FILE"
        exit 0
    fi
    restart_gateway
    exit $?
fi

# Direct restart mode
restart_gateway
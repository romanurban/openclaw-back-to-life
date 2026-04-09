# OpenClaw Health Monitor

A simple launchd/cron script that automatically restarts the OpenClaw gateway when it goes down.

## Features

- **Automatic restart** — Detects when OpenClaw gateway is down and restarts it
- **Telegram notifications** — Optionally sends you a message when restart happens
- **macOS launchd support** — Designed to run as a launchd agent (every 15 minutes)
- **Cross-platform** — Also works with cron on Linux

## Installation

### 1. Clone or download the script

```bash
git clone https://github.com/romanurban/openclaw-healthcheck.git
cd openclaw-healthcheck
```

### 2. Edit configuration (optional)

Open `bin/healthcheck.sh` and set these variables:

```bash
GATEWAY_PORT=18789           # Your OpenClaw gateway port
LOG_FILE="/tmp/openclaw-health.log"
BOT_TOKEN="your:telegram_bot_token"      # Optional: for Telegram notifications
CHAT_ID="your_telegram_chat_id"         # Optional: for Telegram notifications
```

### 3. Install as launchd agent (macOS)

```bash
# Generate and install the plist
python3 bin/generate-plist.py > ~/Library/LaunchAgents/ai.openclaw.healthcheck.plist

# Load it
launchctl load ~/Library/LaunchAgents/ai.openclaw.healthcheck.plist
```

### Or install as cron (Linux/macOS)

```bash
# Run every 15 minutes
*/15 * * * * /path/to/openclaw-healthcheck/bin/healthcheck.sh check
```

## How it works

1. Every 15 minutes, the script checks if OpenClaw gateway is responding on port 18789
2. If down, it tries `openclaw gateway restart`
3. If that fails, it kills the process and lets launchd/cron restart it
4. Sends Telegram notification on success/failure (if configured)

## Testing

```bash
# Check if OpenClaw is alive
./bin/healthcheck.sh check

# Or manually trigger a restart
./bin/healthcheck.sh restart
```

## Requirements

- OpenClaw installed at `/usr/local/bin/openclaw`
- `curl` for HTTP checks
- `launchd` (macOS) or `cron` (Linux) for periodic checks

## License

MIT
#!/usr/bin/env python3
"""Generate launchd plist for OpenClaw Health Monitor"""

import os
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
LABEL = "ai.openclaw.healthcheck"
PLIST_PATH = os.path.expanduser("~/Library/LaunchAgents/ai.openclaw.healthcheck.plist")

CONFIG_TEMPLATE = """<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>{label}</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>{script_path}</string>
        <string>check</string>
    </array>
    <key>StartInterval</key>
    <integer>{interval}</integer>
    <key>RunAtLoad</key>
    <true/>
    <key>StandardOutPath</key>
    <string>/tmp/openclaw-health-launchd.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/openclaw-health-launchd.err</string>
</dict>
</plist>
"""

def generate_plist(interval=900, script_path=None):
    if script_path is None:
        script_path = os.path.join(SCRIPT_DIR, "healthcheck.sh")
    
    plist = CONFIG_TEMPLATE.format(
        label=LABEL,
        script_path=script_path,
        interval=interval
    )
    
    print(f"Generated plist:")
    print(plist)
    print(f"\nTo install:")
    print(f"  1. mkdir -p ~/Library/LaunchAgents")
    print(f"  2. cp {PLIST_PATH} ~/Library/LaunchAgents/")
    print(f"  3. launchctl load ~/Library/LaunchAgents/{os.path.basename(PLIST_PATH)}")

if __name__ == "__main__":
    interval = int(sys.argv[1]) if len(sys.argv) > 1 else 900
    generate_plist(interval)
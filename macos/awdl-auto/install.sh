#!/bin/sh
# Install (or update) the awdl-auto LaunchDaemon. Re-run after changing awdl-auto.sh.
set -e
cd "$(dirname "$0")"
sudo launchctl bootout system/local.awdl-auto 2>/dev/null || true
sudo mkdir -p /usr/local/bin
sudo install -m 755 -o root -g wheel awdl-auto.sh /usr/local/bin/awdl-auto.sh
sudo install -m 644 -o root -g wheel local.awdl-auto.plist /Library/LaunchDaemons/local.awdl-auto.plist
sudo launchctl bootstrap system /Library/LaunchDaemons/local.awdl-auto.plist
echo "awdl-auto installed"

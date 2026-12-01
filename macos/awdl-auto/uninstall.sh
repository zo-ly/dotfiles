#!/bin/sh
# Remove the awdl-auto LaunchDaemon and bring AWDL back up.
sudo launchctl bootout system/local.awdl-auto 2>/dev/null || true
sudo rm -f /Library/LaunchDaemons/local.awdl-auto.plist /usr/local/bin/awdl-auto.sh /var/log/awdl-auto.log
sudo ifconfig awdl0 up
echo "awdl-auto removed"

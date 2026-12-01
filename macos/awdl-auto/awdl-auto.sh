#!/bin/sh
# Keep awdl0 down while Deskflow runs and up otherwise.
# AWDL channel hopping causes 30-80ms Wi-Fi latency spikes that make the Deskflow cursor stutter;
# while Deskflow runs the keyboard and mouse belong to the other machine, so AirDrop/Continuity are not needed.
while true; do
  if /usr/bin/pgrep -qx deskflow-core; then
    want=down
  else
    want=up
  fi
  if /sbin/ifconfig awdl0 | /usr/bin/head -1 | /usr/bin/grep -q '<UP'; then
    have=up
  else
    have=down
  fi
  if [ "$want" != "$have" ]; then
    /sbin/ifconfig awdl0 "$want" && echo "$(/bin/date "+%F %T") awdl0 $want"
  fi
  /bin/sleep 1
done

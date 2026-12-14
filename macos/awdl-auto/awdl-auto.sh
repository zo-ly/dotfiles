#!/bin/sh
# Keep awdl0 down while Oink runs and up otherwise.
# AWDL channel hopping causes 30-80ms Wi-Fi latency spikes that make the Oink cursor stutter;
# while Oink runs the keyboard and mouse belong to the other machine, so AirDrop/Continuity are not needed.
# Oink is watched through its main process, oink-backend (its Finder extension stays up even after Oink quits).
while true; do
  if /usr/bin/pgrep -qx oink-backend; then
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

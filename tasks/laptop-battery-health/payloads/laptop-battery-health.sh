#!/bin/sh
# Prints one line of the battery section of System Information ($4: Condition, Maximum Capacity or Cycle Count).
set -eu

value=$(/usr/sbin/system_profiler SPPowerDataType |
  /usr/bin/awk -F': *' -v key="$4" '{ sub(/^ +/, "") } $1 == key { sub(/%$/, "", $2); print $2; exit }')
echo "<result>${value:-none}</result>"

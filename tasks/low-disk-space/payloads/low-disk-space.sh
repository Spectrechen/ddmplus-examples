#!/bin/sh
# Prints the free space of the data volume in full GB.
set -eu

free=$(/bin/df -Pk /System/Volumes/Data | /usr/bin/awk 'NR == 2 { print int($4 / 1048576) }')
[ -n "$free" ] || { echo "can't read the free space" >&2; exit 1; }
echo "<result>$free</result>"

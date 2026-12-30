#!/bin/sh
# Prints how many full seconds the clock differs from the time server in $4. Doesn't change the clock.
set -eu

# sntp answers with a line like: +0.012345 +/- 0.004321 time.apple.com 17.253.52.125
offset=$(/usr/bin/sntp "$4" 2>/dev/null | /usr/bin/awk '
  { for (i = 1; i <= NF; i++) if ($i ~ /^[+-][0-9]+\.[0-9]+$/) { v = $i } }
  v != "" { sub(/^[+-]/, "", v); print int(v); exit }')
[ -n "$offset" ] || { echo "no answer from $4" >&2; exit 1; }
echo "<result>$offset</result>"

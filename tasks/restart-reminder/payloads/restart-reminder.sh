#!/bin/sh
# Prints the full days since the Mac was started.
set -eu

# kern.boottime looks like: { sec = 1766480000, usec = 123456 } Tue Dec 23 09:53:20 2025
boot=$(/usr/sbin/sysctl -n kern.boottime | /usr/bin/sed -n 's/^{ sec = \([0-9][0-9]*\),.*/\1/p')
[ -n "$boot" ] || { echo "can't read kern.boottime" >&2; exit 1; }
echo "<result>$(( ($(/bin/date +%s) - boot) / 86400 ))</result>"

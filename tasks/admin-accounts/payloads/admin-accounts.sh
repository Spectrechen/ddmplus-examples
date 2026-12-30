#!/bin/sh
# Prints local accounts (UID above 500) that are admins but not in the list of allowed names ($4 to $11).
set -eu
shift 3

extra=""
for user in $(/usr/bin/dscl . -list /Users UniqueID | /usr/bin/awk '$2 > 500 { print $1 }'); do
  /usr/bin/dsmemberutil checkmembership -U "$user" -G admin 2>/dev/null | /usr/bin/grep -q "is a member" || continue
  allowed=no
  for name in "$@"; do
    [ "$name" = "$user" ] && allowed=yes
  done
  [ "$allowed" = yes ] || extra="$extra $user"
done
extra="${extra# }"
echo "<result>${extra:-none}</result>"

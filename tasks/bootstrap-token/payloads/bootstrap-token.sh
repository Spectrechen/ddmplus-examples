#!/bin/sh
# Prints escrowed, missing, unsupported or unknown.
set -eu

status=$(/usr/bin/profiles status -type bootstraptoken 2>&1) || true
case "$status" in
  *"escrowed to server: YES"*) state=escrowed ;;
  *"supported on server: NO"*) state=unsupported ;;
  *"escrowed to server: NO"*) state=missing ;;
  *) state=unknown ;;
esac
echo "<result>$state</result>"

#!/bin/sh
# Prints on, off, encrypting, decrypting, deferred or unknown.
set -eu

status=$(/usr/bin/fdesetup status 2>&1) || true
case "$status" in
  *"Decryption in progress"*) state=decrypting ;;
  *"Encryption in progress"*) state=encrypting ;;
  *"FileVault is On"*) state=on ;;
  *"Deferred enablement"*) state=deferred ;;
  *"FileVault is Off"*) state=off ;;
  *) state=unknown ;;
esac
echo "<result>$state</result>"

#!/bin/sh
# Prints on, off or unknown for one socketfilterfw query ($4: --getglobalstate or --getstealthmode).
set -eu

case "$4" in
  --getglobalstate | --getstealthmode) ;;
  *) echo "unexpected parameter: $4" >&2; exit 1 ;;
esac

answer=$(/usr/libexec/ApplicationFirewall/socketfilterfw "$4" 2>&1) || true
case "$answer" in
  *"State = 0"* | *disabled* | *"is off"*) state=off ;;
  *"State = 1"* | *"State = 2"* | *enabled* | *"is on"*) state=on ;;
  *) state=unknown ;;
esac
echo "<result>$state</result>"

#!/bin/sh
# Prints the state of Gatekeeper or SIP ($4: gatekeeper or sip).
set -eu

case "$4" in
  gatekeeper) answer=$(/usr/sbin/spctl --status 2>&1) || true ;;
  sip) answer=$(/usr/bin/csrutil status 2>&1) || true ;;
  *) echo "unexpected parameter: $4" >&2; exit 1 ;;
esac

case "$answer" in
  *"Custom Configuration"*) state=custom ;;
  *"assessments enabled"* | *"status: enabled"*) state=on ;;
  *"assessments disabled"* | *"status: disabled"*) state=off ;;
  *) state=unknown ;;
esac
echo "<result>$state</result>"

#!/bin/sh
# Runs as the logged-in user ($3). Leaves a note on the desktop once per user.
NOTE="$HOME/Desktop/Welcome.txt"
[ -e "$NOTE" ] || echo "Welcome, $3. This Mac is managed by IT." > "$NOTE"

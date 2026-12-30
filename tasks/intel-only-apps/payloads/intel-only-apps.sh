#!/bin/sh
# Prints the apps in /Applications whose main program only contains Intel code and so needs Rosetta (at most 15 names),
# or none. Runs with the user's rights: it only reads files every user can read.
set -eu
list=""
count=0
for app in /Applications/*.app /Applications/*/*.app; do
  [ -f "$app/Contents/Info.plist" ] || continue
  program=$(/usr/bin/plutil -extract CFBundleExecutable raw -o - "$app/Contents/Info.plist" 2>/dev/null) || continue
  [ -f "$app/Contents/MacOS/$program" ] || continue
  kind=$(/usr/bin/file -b "$app/Contents/MacOS/$program")
  case "$kind" in
    *arm64*) continue ;;
    *Mach-O*x86_64*) ;;
    *) continue ;;
  esac
  name=${app##*/}
  count=$((count + 1))
  [ "$count" -le 15 ] && list="$list, ${name%.app}"
done
[ "$count" -gt 15 ] && list="$list and $((count - 15)) more"
list=${list#, }
echo "<result>${list:-none}</result>"

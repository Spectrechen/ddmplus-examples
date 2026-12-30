#!/bin/zsh
# Puts every example into one temporary bundle and checks it with an installed ddmplus (ddmplus validate).
set -euo pipefail
cd "${0:A:h}/.."
DDMPLUS="${DDMPLUS:-$(command -v ddmplus || echo /usr/local/ddmplus/bin/ddmplus)}"
[[ -x "$DDMPLUS" ]] || { echo "ddmplus is not installed (set DDMPLUS=/path/to/ddmplus)" >&2; exit 1; }
BUNDLE="$(mktemp -d)"
trap 'rm -rf "$BUNDLE"' EXIT
mkdir -p "$BUNDLE/payloads"
for folder in tasks/*/; do
  [[ -d "$folder/payloads" ]] && cp "$folder"/payloads/* "$BUNDLE/payloads/"
done
python3 -c '
import json, glob, sys
tasks = [json.load(open(p)) for p in sorted(glob.glob("tasks/*/task.json"))]
# update-installomator needs a team ID from your own config.json; a placeholder is enough to check the format.
vendors = {"installomator": {"teamID": "ABCDE12345"}}
json.dump({"formatVersion": 2, "vendors": vendors, "tasks": tasks}, open(sys.argv[1], "w"), indent=2)
' "$BUNDLE/config.json"
"$DDMPLUS" validate "$BUNDLE"

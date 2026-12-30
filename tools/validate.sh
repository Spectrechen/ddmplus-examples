#!/bin/zsh
# Puts every example into one temporary configuration and checks it with ddmplus (ddmplus validate).
set -euo pipefail
cd "${0:A:h}/.."
DDMPLUS="${DDMPLUS:-$(command -v ddmplus || echo /usr/local/ddmplus/bin/ddmplus)}"
[[ -x "$DDMPLUS" ]] || { echo "ddmplus is not installed (set DDMPLUS=/path/to/ddmplus)" >&2; exit 1; }
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
python3 -c '
import json, glob, sys
tasks = [json.load(open(p)) for p in sorted(glob.glob("tasks/*/task.json"))]
# update-installomator needs a team ID from your own configuration; a placeholder is enough to check the format.
vendors = {"installomator": {"teamID": "ABCDE12345"}}
json.dump({"formatVersion": 2, "vendors": vendors, "tasks": tasks}, open(sys.argv[1], "w"), indent=2)
' "$WORK/config.json"
"$DDMPLUS" validate "$WORK/config.json"

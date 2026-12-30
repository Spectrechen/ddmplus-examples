# Keep the security agent running

Checks every hour that a security agent is running and signed by its vendor. If not, restarts it once, checks again and reports the result.

Change the program path, the team ID and the launchd label. You find them on a Mac where the agent works:

- path: `ps -axo comm | grep -i <agent>`
- team ID: `codesign -dv <path>` (line `TeamIdentifier`)
- label: `sudo launchctl list | grep -i <vendor>`

`agentHealth` is `compliant`, `remediated <time>`, `failed <time>: still not compliant` or `failed <time>: fix failed`, so your MDM can group Macs by it. Only a copy running as root counts (`"as": "root"`), because any user could start another one. If the vendor's agent protects itself against restarts, use the vendor's repair command in a script as the fix. For a large fleet, add a `rollout` to start with a share of the Macs.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.3 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

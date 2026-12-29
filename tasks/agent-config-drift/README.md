# Repair an agent that talks to the wrong server

Checks every four hours that an agent's settings file names the right server. Repairs it with a Jamf policy, but only after three wrong results within a day.

Change the file, the key and the expected value; for JSON, INI and text files see "Tests in `if` actions" in [CONFIG.md](../../docs/CONFIG.md). Give the repairing policy the custom trigger `repair-agent`, or use a script or a package action instead.

Waiting for the third wrong result avoids a repair while the vendor's own updater rewrites the file. The value found is reported in `agentServer`, which every user can read: don't point this at a key with a secret.

- Needs: the jamf binary
- MDM: Jamf Pro
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

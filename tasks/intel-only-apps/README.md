# Find apps that still need Rosetta

Lists once a week the apps in /Applications that only contain Intel code, so you can replace them before macOS 28, where Rosetta only works for certain older games.

`intelOnlyApps` holds up to 15 app names, or `none`. The check looks at each app's main program with the user's rights and starts nothing. It doesn't find Intel-only plug-ins, command line tools or apps in other folders.

report.json is readable by every user of the Mac, and so is the list of apps.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

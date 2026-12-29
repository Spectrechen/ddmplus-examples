# Check that the VPN can work

Checks once a day and after a restart that everything a VPN or network filter needs is there: its configuration profile, its approved system extension and its running app. Reports the first thing that is missing.

Change the profile identifier, the extension's bundle ID and team ID, and the path of the app's program. `systemextensionsctl list` shows the bundle ID and team ID on a Mac where it works, `sudo profiles list` the profile identifier.

`vpnReady` is `ok`, `profile missing`, `extension not active` or `app not running`. `vpnExtension` holds the extension's state; `activated waiting for user` means that the MDM's system extension profile is missing or arrived after the app.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

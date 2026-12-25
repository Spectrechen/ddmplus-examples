# Report the application firewall

Reports once a day whether the application firewall and its stealth mode are on. It asks Apple's command line tool, because macOS 15 and later no longer keep these settings in a property list.

`firewall` and `firewallStealth` are `on`, `off` or `unknown`. Scripts that read
`/Library/Preferences/com.apple.alf.plist` stopped working with macOS 15; this one uses `socketfilterfw`.

The task only reports. Turn the firewall on with a configuration profile (`com.apple.security.firewall`), so users can't
switch it off again. Remove the second action if you don't require stealth mode: it also stops the Mac from answering
ping, which some monitoring needs.

Read the values in your MDM with a carrier script, e.g. `ddmplus carrier jamf-ea values.firewall` or
`ddmplus carrier intune-attribute values.firewall`.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

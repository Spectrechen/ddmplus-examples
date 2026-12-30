# Report FileVault and finish a pending activation

Reports the FileVault state once a day. If FileVault is set up but waits for the user to log out, asks the user to do that.

`sec_fileVault` is `on`, `off`, `encrypting`, `decrypting`, `deferred` (turned on by a profile with `Defer`, waiting for the
user) or `unknown`.

The user hears about it only for `deferred`, at most once a day, because that is the one state they can change
themselves. For `off`, check the FileVault profile in your MDM. Change the text if your profile asks at login instead
of logout.

The task doesn't check whether the MDM holds a valid recovery key; only the MDM knows that. `collect security` also writes
the SIP, firewall, Gatekeeper and bootstrap token state (`sec_…`).

Read the values in your MDM with a carrier script, e.g. `ddmplus carrier jamf-ea values.sec_fileVault` or
`ddmplus carrier intune-attribute values.sec_fileVault`.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

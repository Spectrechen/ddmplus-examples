# Report FileVault and finish a pending activation

Reports the FileVault state once a day. If FileVault is set up but waits for the user to log out, asks the user to do that.

`filevault` is `on`, `off`, `encrypting`, `decrypting`, `deferred` (turned on by a profile with `Defer`, waiting for the
user) or `unknown`.

The user hears about it only for `deferred`, at most once a day, because that is the one state they can change
themselves. For `off`, check the FileVault profile in your MDM. Change the text if your profile asks at login instead
of logout.

The task doesn't check whether the MDM holds a valid recovery key; only the MDM knows that.

Read the values in your MDM with a carrier script, e.g. `ddmplus carrier jamf-ea values.filevault` or
`ddmplus carrier intune-attribute values.filevault`.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

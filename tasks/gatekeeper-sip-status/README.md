# Report Gatekeeper and System Integrity Protection

Reports once a day and after a restart whether Gatekeeper and System Integrity Protection (SIP) are on.

`gatekeeper` is `on`, `off` or `unknown`; `sip` is `on`, `off`, `custom` (partly switched off) or `unknown`.

Both are on by default, so anything else means somebody changed it. SIP can only be switched in macOS Recovery, which is
why the task also runs after a restart. It only reports: enforce Gatekeeper with a configuration profile
(`com.apple.systempolicy.control`), and turn SIP back on in Recovery. Developer Macs may have a reason for `custom`.

Read the values in your MDM with a carrier script, e.g. `ddmplus carrier jamf-ea values.sip` or
`ddmplus carrier intune-attribute values.sip`.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

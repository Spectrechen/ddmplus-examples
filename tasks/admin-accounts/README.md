# Report unexpected local admin accounts

Reports once a day which local accounts have administrator rights although they are not on your list of allowed admins.

Change `parameters` to the short names of the accounts that may be administrators (up to 8, one per item), e.g. your
management account. `adminAccountsExtra` is `none` or the other admins' short names separated by spaces.

Nested groups count too, because the script asks macOS for the effective membership. It only reports: it does not take
rights away and does not tell the user. The short names end up in report.json, which every user of the Mac can read.

Read the values in your MDM with a carrier script, e.g. `ddmplus carrier jamf-ea values.adminAccountsExtra` or
`ddmplus carrier intune-attribute values.adminAccountsExtra`.

The check follows a rule of the macOS Security Compliance Project (NIST and others, CC BY 4.0).

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

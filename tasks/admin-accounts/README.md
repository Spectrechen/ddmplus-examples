# Report unexpected local admin accounts

Reports once a day which local accounts have administrator rights although they are not on your list of allowed admins.

Change `allowed` to the short names of the accounts that may be administrators, e.g. your management account. `adminAccountsExtra` is `none` or the other admins' short names separated by spaces;
`adminAccounts` is `ok` or `unexpected`. Only accounts with a user ID above 500 are checked, so hidden system accounts
don't show up.

Nested groups count too, because the check asks macOS for the effective membership. It only reports: it does not take
rights away and does not tell the user. The short names end up in report.json, which every user of the Mac can read.

Read the values in your MDM with a carrier script, e.g. `ddmplus carrier jamf-ea values.adminAccountsExtra` or
`ddmplus carrier intune-attribute values.adminAccountsExtra`.

The check follows a rule of the macOS Security Compliance Project (NIST and others, CC BY 4.0).

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

# Report a missing bootstrap token

Reports whether the MDM holds the Mac's bootstrap token, and whether the logged-in user has a secure token. Without the token, Macs with Apple silicon may need a user's password to install managed updates.

`sec_bootstrapToken` is one of:

- `escrowed`: the MDM has it.
- `missing`: the MDM supports it but doesn't have it. macOS tries to create and send it whenever a user with a secure
  token logs in, so look at `acct_secureToken` first: if the user has none, a login won't help.
- `unsupported`: the MDM says it doesn't support bootstrap tokens; check the enrollment.
- `unknown`: the answer of `profiles` wasn't recognised.

Nothing is repaired here on purpose: creating the token by hand (`profiles install -type bootstraptoken`) needs an
administrator's password, which doesn't belong in a task. `collect accounts` also writes the other `acct_` values
(user name, password age, failed logins); remove that action if you don't want them. `collect security` also writes the FileVault, SIP, firewall and Gatekeeper state (`sec_…`).

Read the values in your MDM with a carrier script, e.g. `ddmplus carrier jamf-ea values.sec_bootstrapToken` or
`ddmplus carrier intune-attribute values.sec_bootstrapToken`.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

# Watch Platform SSO

Checks twice a day whether the Mac is registered for Platform SSO and the user's sign-in is still valid. Asks the user to sign in again if it has expired.

`ssoHealth` is `ok`, `not registered` or `sign-in expired`; more in the `sso_…` values. Keys and tokens are never read into the report.

An incomplete registration counts as not registered. The task doesn't notify the user in that case, because your identity provider's app shows its own registration notice.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

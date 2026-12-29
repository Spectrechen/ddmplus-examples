# Check the MDM connection when check-ins fail

When the MDM client logs 3 errors within 15 minutes, checks whether the MDM server is reachable and records the result and the enrollment state.

Uses a unified log rule: messages of level error or fault from `/usr/libexec/mdmclient`. Only messages from root and
system processes count, so a user can't start it by writing fake log entries. `limit.atMostEvery` keeps it to once an
hour. Report keys: `mdmCheckin`, `mdmReach` and the `collect management` values.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later (log rules)
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

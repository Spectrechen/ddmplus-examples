# Check the clock

Compares the Mac's clock with a time server once a day and reports the difference. From about 5 minutes on, Kerberos sign-in fails, often without a helpful message.

Change `server` to your own time server if you have one. `clockOffsetSeconds` is the difference in full seconds,
without the direction. `clockState` is `ok`, `wrong` above 270 seconds (`within`, the limit the CIS benchmark
uses) or `no answer`.

`no answer` usually means that UDP port 123 is blocked, which is common in company networks.

The task doesn't set the clock. Turn on automatic time with a configuration profile, and check that the Macs can reach
the time server.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

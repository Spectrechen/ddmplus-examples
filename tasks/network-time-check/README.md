# Check the clock

Compares the Mac's clock with a time server once a day and reports the difference. From about 5 minutes on, Kerberos sign-in fails, often without a helpful message.

Change `time.apple.com` to your own time server if you have one. `clockOffsetSeconds` is the difference in full seconds,
without the direction. `clockState` is `wrong` above 270 seconds, the limit the CIS benchmark uses.

If the server doesn't answer (UDP port 123 is often blocked in company networks), the task fails and tries twice more; the
values then keep their last state.

The task doesn't set the clock. Turn on automatic time with a configuration profile, and check that the Macs can reach
the time server.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

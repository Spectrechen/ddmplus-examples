# Run heavy Jamf policies at night

Runs the policies behind a custom trigger once a night, only while the Mac is on power, online and hasn't been used for 30 minutes.

In Jamf Pro, give the policies the custom trigger `nightly`. The task becomes due at 22:00 and waits until every condition holds; if the Mac sleeps or stays in use the whole night, it waits for the next night's window.

ddmplus doesn't wake a sleeping Mac. For laptops that are closed at night, add a copy of this task with a window at lunch time.

- Needs: the jamf binary
- MDM: Jamf Pro
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

# Ask for a restart after two weeks

Reports how many days ago the Mac was started and, on Mondays and Thursdays, asks the user to restart once it has been running for 14 days or more.

Change `greaterThan` (13 means "14 days or more"), the days and the text. The task never restarts the Mac itself.

`uptimeDays` counts full days since the last start, including the time the Mac was asleep. It is updated only when the
task runs, so expect it to be up to four days old.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

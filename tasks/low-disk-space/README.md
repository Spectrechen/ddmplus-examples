# Warn when the disk is almost full

Reports the free disk space once a day and asks the user to make room when less than 15 GB are left, before updates fail.

Change `lessThan` (in GB) and the number in this text if you change it. 15 GB is a starting point, not a limit set by
Apple: a new major version of macOS needs more.

`diskFreeGB` is what `df` reports for the data volume, in full GB (1024³ bytes). Finder can show more, because it counts
space macOS can free by itself (purgeable), such as local snapshots.

If your config.json already fills `diskFreeGB` in `reports.values`, change the key here. The note comes once a day while
the disk is almost full. The task deletes nothing.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

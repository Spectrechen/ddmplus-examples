# Warn when the disk is almost full

Reports the free disk space once a day and asks the user to make room when less than 15 GB are left, before updates fail.

Change `lessThanGB` to your limit. 15 GB is a starting point, not a limit set by
Apple: a new major version of macOS needs more.

`diskFreeGB` is the free space of the data volume in GB (10⁹ bytes), e.g. `12.4`. Finder can show more, because it counts
space macOS can free by itself (purgeable), such as local snapshots.

If your config.json already fills `diskFreeGB` in `reports.values`, change the key here. The note comes once a day while
the disk is almost full. The task deletes nothing.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

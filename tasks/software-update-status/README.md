# Report available Apple updates

Looks for Apple software updates once a week, reports them and points the user to System Settings if there are any.

The task writes the `upd_` values (count, titles, restart needed, new major version). `softwareupdate` can take minutes,
so keep it at once a week or at least 6 hours apart.

The note also appears when the only update is a new major version of macOS. Remove the `if` action if your MDM enforces
updates with a deadline, and use `update-deadline-reminder` instead, so users don't get two kinds of notes. Updates your
MDM defers may be missing from the list.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

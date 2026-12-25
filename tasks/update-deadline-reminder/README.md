# Remind of the macOS update deadline

Reads the deadline of a macOS update enforced by the MDM (DDM), reports it and reminds the user once a day during the last days before it and when it has passed.

Works with an MDM that enforces updates by declaration (`softwareupdate.enforcement.specific`). Without such a
declaration `enf_state` is `none` and nobody is told anything.

macOS shows its own notes before the deadline. This task is most useful if you turned them off (`Notifications` set to
`false` in the software update settings, which leaves only those of the last hour) or want your own wording. Change
`lessThan` (4 means "3 days or less") and the texts.

The `enf_` values show in the MDM which Macs are past due.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

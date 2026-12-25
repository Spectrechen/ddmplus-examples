# Report battery health

Reports the battery's condition, maximum capacity and cycle count once a week, so worn batteries can be replaced before users complain.

- `batteryCondition`: `Normal` or `Service Recommended`, as in System Information.
- `batteryCapacity`: percent of the original capacity, without the percent sign. Intel Macs may not show it.
- `batteryCycles`: Apple lists the maximum for each model (1000 for most).

A Mac without a battery reports `none` for all three. Go by the condition first; the other two help you plan. Apple
designs batteries to keep up to 80% at the maximum cycle count.

Use the values for a list in your MDM, e.g. with `ddmplus carrier jamf-ea values.batteryCondition` or
`ddmplus carrier intune-attribute values.batteryCondition`. The user isn't told, because replacing the battery is up to IT.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

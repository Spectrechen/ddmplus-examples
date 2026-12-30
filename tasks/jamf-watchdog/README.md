# End jamf policy runs stuck for over 2 hours

Ends jamf policy runs that have been running for more than 2 hours, so a hung policy doesn't block later ones.

- Needs: jamf
- MDM: jamf
- ddmplus 0.7.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

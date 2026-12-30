# Update inventory now

Lets a user or the helpdesk send a Jamf inventory update at once with `ddmplus start inventory-now`, without administrator rights.

Useful after installing or removing something that a smart group looks at. Offer the command in a Self Service script, or read it out on the phone. It has no schedule: it only runs on request, at most every 15 minutes. `ddmplus start` alone lists the tasks a user may start.

- Needs: the jamf binary
- MDM: Jamf Pro
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

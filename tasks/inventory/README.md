# Inventory every 4 hours

Sends a Jamf inventory update every 4 hours (spread over 30 minutes per Mac) and when the network changes, once the Mac is online.

- Needs: jamf
- MDM: jamf
- ddmplus 0.7.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

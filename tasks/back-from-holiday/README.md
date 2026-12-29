# Catch up after a long absence

When a Mac comes back after five days or more, collects its sign-in, update and security state at once and tells the user if a macOS update is overdue.

After a holiday, a Mac often has an expired sign-in and a missed update deadline on the same morning. This task brings the report up to date right away instead of waiting for each task's schedule. Change `5d` as you like; with Jamf Pro, add `{ "jamf": "recon" }` at the end so the values arrive soon.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

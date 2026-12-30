# Keep Installomator up to date

Updates an installed Installomator to the latest release once a week, so its download addresses and labels stay current.

Vendors move their downloads, and an old Installomator then fails for those apps. This task runs on Monday, before
`update-apps-weekly` on Wednesday.

Install Installomator with your MDM first. ddmplus never installs it: without it the task fails with
`Installomator not installed`.

**Needs a setting:** `vendors.installomator.teamID` in your config.json, the team that signed Installomator's package.
Download the package from the release page, run `pkgutil --check-signature Installomator-<version>.pkg` and copy the team
ID in brackets.

A new release reaches all Macs within a week without a test by you. If you want to test first, deploy Installomator from
your MDM instead. The Macs need to reach github.com.

- Needs: Installomator
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

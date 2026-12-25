# Keep Installomator up to date

Installs Installomator or updates it to the latest release once a week, so its download addresses and labels stay current.

Vendors move their downloads, and an old Installomator then fails for those apps. This task runs on Monday, before
`update-apps-weekly` on Wednesday.

**Needs a setting:** `vendors.installomator.teamID` in your config.json, the team that signed Installomator's package.
Download the package from the release page, run `pkgutil --check-signature Installomator-<version>.pkg` and copy the team
ID in brackets.

A new release reaches all Macs within a week without a test by you. If you want to test first, deploy Installomator from
your MDM instead. The Macs need to reach github.com.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

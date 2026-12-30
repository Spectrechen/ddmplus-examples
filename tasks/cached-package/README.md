# Install a package that Jamf cached

Installs mandatory software from a package that a Jamf policy cached on the Mac, if the app is missing or too old.

In Jamf Pro, create a policy with the package action **Cache**, the custom event `cacheExampleTool` and the frequency Ongoing. The task runs that policy only if the app is missing or too old, and then installs the package from Jamf's cache folder.

Change the app, the version, the event, the package's file name, `sha256` (`shasum -a 256 tool.pkg`), `teams` (`pkgutil --check-signature tool.pkg`) and `receipt` (`pkgutil --pkgs` on a Mac that has it). The hash in the example is a placeholder, so nothing is installed until you change it.

If Jamf didn't cache the package, the task fails with `package not on this Mac`. ddmplus leaves the cached file on the Mac.

- Needs: Jamf Pro
- MDM: Jamf Pro
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

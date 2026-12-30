# Start a Jamf policy if an app is missing

Checks every four hours whether a mandatory app is installed in at least the version you need, and starts the Jamf policy that installs it if not.

In Jamf Pro, create a policy that installs the app, with the custom event `installExampleTool` and the frequency Ongoing. Jamf installs and logs it; ddmplus only notices that the app is missing and starts the policy.

Change the app, the version and the event.

- Needs: Jamf Pro
- MDM: Jamf Pro
- ddmplus 0.7.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

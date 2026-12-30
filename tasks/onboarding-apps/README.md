# Install the standard apps on a new Mac

Installs a set of apps with Installomator once per Mac, as soon as the first user is logged in and it is on power, and tells them when the Mac is ready.

Change the Installomator labels to your standard apps. The task runs once per Mac; if a download fails, it tries again every hour until everything worked. Install Installomator first, with your MDM: ddmplus doesn't install it, and the task fails without it.

To run it again on one Mac: `sudo ddmplus resetTask onboarding-apps`.

- Needs: Installomator
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

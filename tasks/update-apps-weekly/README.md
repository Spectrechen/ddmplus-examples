# Update common apps once a week

Updates Chrome, Firefox, Slack and Zoom with Installomator once a week, but only those that are installed. Asks before it closes an app that is in use.

Each app has its own `if` test, because Installomator installs an app that is missing. To add an app, copy one block and
change the path, the label and the `report` key. The labels are the file names in Installomator's `fragments/labels`
folder.

- If an app is open, the user is asked; without an answer within `promptTimeout` (1 hour) the update waits for next week.
- A task stops at its first failed action, so if one download fails, the apps after it wait too. Put the most important
  app first, or make one task per app.
- Installomator must be installed (see the example `update-installomator`), and its default path is
  `/usr/local/Installomator/Installomator.sh`.
- `firefoxpkg` installs the US English build. Leave Firefox out if you use another language or the ESR version.
- Leave out apps that your MDM or their own updater already keeps current.

- Needs: installomator
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

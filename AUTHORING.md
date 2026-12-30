# Writing examples (guide for authors, including AI agents)

This guide is for anyone filling this repository with examples, for instance a Claude session working from the cloud
without a Mac. Read [CONTRIBUTING.md](CONTRIBUTING.md) (rules, folder layout) and [docs/CONFIG.md](docs/CONFIG.md)
(the task format, with every trigger, condition, test and action) first. The existing folders in `tasks/` show the
style.

## Goal

Examples a Mac administrator can take as they are or with small changes: real, common problems on managed Macs
(Jamf Pro, Intune or any MDM), solved with ddmplus tasks. Good examples:

- Use typed actions where they exist (`jamf`, `collect`, `if` tests, `notify`, `patch`, `brew`, `service`,
  `watchdog`, report values). No scripts and no other files: ddmplus doesn't deliver them, admins install their own.
- New in 0.8.0 (set `minVersion` to `0.8.0`): the tests `admins`, `certificate` and `clock`, `report` on `uptime`,
  `collect battery`, `collect apps`, and `bootstrapToken` in `collect security`.
- Report what they found (`report` keys) so the MDM can show it, and tell the user only when the user can do something.
- Prefer the ddmplus 0.7.1 building blocks where they fit (set `minVersion` to `0.7.1`): `remediate` (check, fix,
  check again, with a `report` key) for anything "make sure X is so"; built-in tests `process`, `extension`,
  `profile`, `uptime`, `diskFree`, `battery`, `script`; `collect security`. Don't add `rollout` to examples: that's
  the admin's choice per fleet; mention it in the README where a staged start makes sense.
- Also new in 0.7.1 (same `minVersion`): `receipt` and `version` on a package action, so an installed package isn't
  installed again; `userCanStart` for tasks a user may start with `ddmplus start <id>` (always with a `limit`, and only
  for harmless tasks such as an inventory update); `collect mscp` for the results of the admin's own mSCP compliance
  script (never include the generated script or its rules in an example, say in the README how to make it).
- May start on unified log messages (`{"log": {…}}` in `when.events`, ddmplus 0.7.1, docs/CONFIG.md "Log messages"):
  always with the logging `process`, narrowed by `subsystem`, `contains` or `level: error`, with `count`/`within`
  and a `limit`. Set `minVersion` to `0.7.1` for those.
- Are calm: sensible `limit`, `if` conditions (user logged in, network, power) and spread (`jitter`).
- Explain in README.md what to change (labels, texts, thresholds).

## How to work

1. Research problems first, from public sources only: Apple Platform Deployment and Apple developer documentation,
   Apple's device-management schema, Jamf and Microsoft Learn documentation, public security advisories, and
   openly licensed admin projects on GitHub. Write the links into `sources`. Don't copy code you can't licence; never
   decompile or copy from vendor agents; don't paste forum posts.
2. Write each task by the rules of docs/CONFIG.md. If the format can't express something, say so in the pull request
   instead of inventing keys: ddmplus refuses unknown keys.
3. Set `"status": "draft"` and `"minVersion": "0.7.0"` (or `0.7.1` if it uses anything new in 0.7.1).
4. Run `python3 tools/build-index.py`; it must pass. Commit `index.json` too.
5. Open a pull request per batch of at most 5 related examples, on a branch, never pushing to main. In the pull
   request list each example with one line, its sources, and anything you were unsure about.

## Ideas to look into

Security and compliance reporting (FileVault, firewall, Gatekeeper, SIP, screen lock, local admin accounts),
update hygiene (app updates with Installomator labels, update deadlines, reminders), network and proxy health,
certificate and Kerberos/SSO expiry, disk and battery health, onboarding and offboarding steps, developer machines
(Homebrew, npm, Xcode tools), MDM agent health (check-in, inventory age, stuck runs), printers and shared devices.
Check `tasks/` and open pull requests first so you don't write what already exists.

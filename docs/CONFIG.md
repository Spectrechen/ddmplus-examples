# config.json reference (formatVersion 2)

This is the config.json format of ddmplus. Check a file with `ddmplus validate <config.json>`.

Decoding is strict: an unknown key anywhere is an error that names the key, so typos fail in `validate` instead of
being ignored.

## Where it comes from
1. **From the MDM** (main channel): Managed Preferences for the domain `com.spectrechen.ddmplus`, in Jamf Pro delivered
   by a Blueprint through DDM ([how](https://github.com/Spectrechen/ddmplus-examples#using-a-task-by-hand)). The domain holds the same keys as `config.json`.
2. **Local**: `/Library/Application Support/ddmplus/config.json` (or `ConfigPath` from the managed preferences). Managed
   preferences that hold only settings win over the file's `settings`. The file must be owned by root and not writable
   by others, in root-owned folders, so only an administrator (who could run anything as root anyway) can place it. It
   exists for tests. To switch it off, set `DisableLocalConfig` to `true` in the managed preferences.

ddmplus doesn't deliver files. Scripts, packages and Brewfiles are named by their absolute path on the Mac, where your
MDM installed them.

If a new configuration is invalid (a typo in the Blueprint), ddmplus keeps running the **last valid
configuration** of the same channel and reports `health.configError` plus `health.usingLastGood: true`. It keeps
a root-only copy of each configuration that loaded without errors in
`/Library/Application Support/ddmplus/last-good/` and renews it when the configuration changes. The copy has no expiry: watch `health.configError`. Without a copy, or with
`KeepLastGoodConfig` set to `false`, ddmplus runs nothing, keeps its state (once-only tasks don't run again when the
configuration comes back) and allows only read-only verbs. A *removed* configuration (preferences or file gone) always
stops ddmplus and deletes its copy.

## Top level

```json
{
  "formatVersion": 2,
  "settings": { "DeniedVerbs": ["resetTask"], "AllowForce": false, "MaxParallel": 4, "LogLevel": "info" },
  "vendors": {
    "jamf": { "path": "/usr/local/jamf/bin/jamf", "teamID": "…" },
    "notify": { "order": ["ratatoskr", "swiftDialog", "osascript"] },
    "ratatoskr": { "install": { "url": "https://www.spectrechen.de/releases/Ratatoskr-0.1.4.pkg", "sha256": "…" } }
  },
  "brand": { "name": "Acme IT", "icon": "/Library/Application Support/Acme/logo.png", "helpdesk": "the IT Service Desk, +49 89 1234-567", "helpdeskURL": "https://help.acme.example" },
  "tasks": [ … ],
  "reports": { … }
}
```

| Key | Meaning |
|---|---|
| `settings` | `AllowedVerbs`, `DeniedVerbs`, `AllowForce`, `ConfigPath`, `MaxParallel` (1–16), `LogLevel` (`debug`, `info`, `notice`, `error`), `HelpdeskMaxPause` (1m–24h, see [Helpdesk pause](#helpdesk-pause)), `KeepLastGoodConfig` (default `true`, see above), `DisableLocalConfig` (managed preferences only) |
| `vendors.jamf.path` | The jamf binary (default `/usr/local/jamf/bin/jamf`). Must be root-owned in root-owned folders |
| `vendors.jamf.teamID` | Optional: the binary's code signature must carry this team ID |
| `vendors.jamf.verifySignature` | Default `true`: `codesign --verify --strict` plus a Developer ID chain. Only test setups turn it off |
| `vendors.notify.order` | Who shows `notify` actions, first that works wins. Default `["ratatoskr", "swiftDialog", "osascript"]` |
| `vendors.ratatoskr` | `path` (default `/Applications/Ratatoskr.app/Contents/MacOS/ratatoskr-cli`), `teamID` (default `23VFRTF5KC`), `verifySignature`, optional `install` |
| `vendors.swiftDialog` | `path` (default `/Library/Application Support/Dialog/Dialog.app/Contents/MacOS/Dialog`, the signed binary; `/usr/local/bin/dialog` is an unsigned wrapper script), `teamID` (default `PWA5E9TQ59`), `verifySignature`, optional `install` |
| `brand` | Company wording for user texts: `name` fills `{brand}` (default "IT"), `helpdesk` fills `{helpdesk}` (default "your IT support"), `helpdeskURL` (https) fills `{helpdeskURL}`; `icon` (absolute path or `sf:<symbol>`) goes to Ratatoskr as the notice icon. Deadlines, escalation and buttons stay in Ratatoskr's own profile |
| `vendors.installomator` | `path` (default `/usr/local/Installomator/Installomator.sh`; must be root-owned and not writable by others; a script has no code signature), `teamID` (signer of Installomator's release pkg, needed by `update installomator`; no default, check it with `pkgutil --check-signature`) |
| `vendors.<tool>.install` | `{"url": "https://…pkg", "sha256": "…", "teams": ["…"]}`: if the tool is missing when a `notify` needs it, ddmplus downloads the pkg, checks the hash and the Developer ID Installer team (default: the tool's `teamID`) and installs it |

## Tasks

```json
{
  "id": "monday-updates",
  "name": "20 Monday update policy",
  "when": { "calendar": [ { "weekday": "mon", "time": "09:00" } ], "jitter": "20m" },
  "if": { "screenUnlocked": true, "onACPower": true },
  "missed": "catchUp",
  "retries": { "count": 3, "after": "30m" },
  "actions": [ { "jamf": "policy", "id": 123 } ]
}
```

| Key | Meaning | Default |
|---|---|---|
| `id` | Letters, digits, `.`, `_`, `-`, max 64; `report.` is reserved | required |
| `name` | Logs and run order | `id` |
| `enabled` | | `true` |
| `when` | Triggers; **any** makes the task due | required, at least one |
| `if` | Conditions; **all** must hold before a due task starts | none |
| `missed` | `catchUp`: a schedule slot missed while the Mac was off or asleep runs at the next chance. `skip`: a slot runs only within 10 minutes of its time | `catchUp` |
| `limit` | `{"once": "perComputer"}`, `{"once": "perUser"}` (per console user on this Mac) or `{"atMostEvery": "1d"}` (since the last success) | none |
| `retries` | `{"count": 1…10, "after": "15m"}`: after a failure the task becomes due again after `after`, up to `count` times | none |
| `timeout` | Default timeout for each action | `30m` |
| `userCanStart` | `true` | Users may start the task with `ddmplus start <id>` (no admin rights; `ddmplus start` alone lists these tasks), e.g. from a Self Service or Company Portal script, a helpdesk call or Terminal. The request only makes the task due: `if`, `limit` and rollout apply as always, and the task can be asked for again only after 5 minutes, whoever asks. "Users" means every account on the Mac, also in a remote session. A task with `userCanStart` may have an empty `when` (it then runs only on request). Root may start any task this way | `false` |
| `rollout` | `{"percent": 10}` or `{"percent": 10, "start": "2027-01-10", "full": "2027-01-24"}` | Staged rollout: only this share of Macs runs the task; with `start` and `full` (dates, local midnight) the share is 0 before `start`, `percent` on `start` and grows evenly to 100 % on `full`. Each Mac has one stable bucket from its hardware UUID, the same for every task, so the same Macs are always the first ring. Macs outside it skip the task completely (events and missed slots are not saved up); `ddmplus tasks` shows `rollout`, the report `not in rollout`, `ddmplus plan` the estimated day this Mac joins, and `run` refuses without `--force`. When a Mac joins, the first run is spread like a new task's | all Macs |
| `parallel` | Runs beside all other tasks (at most `MaxParallel` of these at once); not allowed with packages. See [Which tasks wait for each other](#which-tasks-wait-for-each-other) | `false` |
| `actions` | Run in order; the task stops at the first failure | required |

Durations: `"30s"`, `"5m"`, `"2h"`, `"1d"` or a number of seconds. Times: `"HH:MM"`, 24 h, the Mac's local time.

Tasks that are due at the same time run in `name` order, numbers sorted numerically and case ignored (as Jamf orders
policies) if they wait for each other, see below. A due task waits while its conditions don't hold; more triggers while
it waits don't queue more runs. A trigger while the task runs starts it once more afterwards.

### Which tasks wait for each other

The service sorts tasks into groups by what they do. Tasks of one group run one after the other in `name` order;
the groups run side by side. Schedules, events, helpdesk requests and the report go on while tasks run.

| Group | Tasks | At once |
|---|---|---|
| Root | jamf, packages, patches, `update`, scripts as root | 1 |
| User | anything with a script as the user, Homebrew, or a patch that asks the user (`prompt_user…`): a user can stall these | 1 |
| Reports | report scripts as root, `collect` | 1 |
| Quick | only watchdog, service restarts, notifications, report texts and checks | `MaxParallel` |
| Parallel | tasks with `parallel` | `MaxParallel` |

- One user-dependent action puts the whole task in the user group. Keep important root work in a task of its own.
- If one task needs another's result, use `after`; the name order doesn't reach across groups.
- Only one action installs software at a time, whatever the group: packages, patches and `jamf policy`. Patches that ask
  the user are the exception, so an ignored prompt doesn't block other installs; macOS queues installer packages itself.
- `ddmplus run` starts at once beside the service, but never a task that is running already, and it waits at most a
  minute for another install. `ddmplus tasks` shows `running` and `waiting for other tasks to finish`.
- If the service stops while a task runs (restart, update), the task runs again when the service is back. Write scripts
  so that this does no harm.
- `ddmplus agent --once` runs the due tasks one after the other and ends when they are done.

### `when`

| Key | Example | Notes |
|---|---|---|
| `every` | `"4h"` | At least `1m`. `validate` warns below `15m` for `jamf recon`. A new task runs once soon, at a per-Mac moment within its jitter and at most an hour, because a new configuration reaches every Mac in the same minute; then once per interval |
| `calendar` | `[{"weekday": ["mon", "thu"], "time": "09:00"}, {"day": 1, "time": "12:00"}, {"time": "18:00"}]` | `weekday` (one or a list), or `day` of the month, or neither (every day) |
| `jitter` | `"20m"` | Per-Mac offset, stable (derived from the hardware UUID and the task ID). For `every` it defaults to the whole interval, so Macs spread out. Calendar tasks have none by default; `validate` warns when a calendar task without jitter runs jamf, patch, update, brew or downloads a package |
| `events` | `["startup", "login", "wake", "networkChange", "configChanged", {"fileChanged": "/path"}, {"returned": "5d"}, {"log": {…}}]` | See below |
| `after` | `[{"task": "inventory", "result": "succeeded"}]` | `succeeded` (default), `failed` or `finished`; due as soon as that task ends. No loops |
| `valueMatches` | `[{"report": "values.diskFreeGB", "lessThan": 20}]` | `equals`, `notEquals`, `lessThan`, `greaterThan` (numeric). Triggers when the match turns true, not while it stays true |

Events are changes the agent notices between its passes (every 15 s). The first start after installing ddmplus only
records a baseline, so nothing fires then. `startup`: the boot time changed. `login`: a different console user, or any
user after a startup. `wake`: `kern.waketime` changed. `networkChange`: the set of active addresses changed (not on
startup). `configChanged`: config.json's hash changed. `fileChanged`: inode, size or modification time changed. `returned`: the
agent saw no pass for at least this long (Mac off, asleep or away; at least `1h`), e.g. back from holiday.

#### Log messages (`log`)
`{"log": {"process": "/usr/libexec/mdmclient", "subsystem": "com.apple.ManagedClient", "level": "error", "count": 3, "within": "10m"}}`
starts the task when matching unified log messages appear. The same object works as an `if.log` test.

| Key | Meaning | Default |
|---|---|---|
| `process` | Path of the process that logs (required) | |
| `subsystem`, `category` | Must match exactly | any |
| `contains` | Text the message must contain (case-sensitive) | any |
| `level` | `error`: only error and fault messages; `any`: default and info too (debug is never read) | `any` |
| `count`, `within` | Hits needed within the window (1–100, 1m–24h); after firing the count starts again | `1`, `10m` |
| `anyUser` | Also count messages from processes running as a normal user | `false` |
| `report` | `if.log` only: report key for "3 in 10m" / "none in 10m" | |

- Anyone can write log messages under any subsystem name. That's why `process` is required and, unless `anyUser` is
  set, only messages from root and system accounts (uid below 500) count. That isn't proof of origin: programs like
  `sudo` always log as root, whoever starts them, and system services log text that users influence. So a user may be
  able to start the task again and again: give it `limit.atMostEvery` (the validator warns). A log message only decides *when* a task
  runs; its text never goes into scripts, placeholders, notifications or reports.
- The agent runs one `log stream` for all log events of the configuration, only while at least one enabled task has
  one, and stops it when the configuration no longer does. Hits are checked at the next pass (every 15 s).
- At most 20 different log events per configuration. Texts may not contain quotes, backslashes or line breaks. Narrow
  rules are cheaper: add `subsystem`, `contains` or `level: error` (the validator warns otherwise).
- Find the values with `log stream --style ndjson --predicate 'process == "mdmclient"'`: `processImagePath`,
  `subsystem`, `category`, `messageType`.

### `if`

| Key | Example | Checked with |
|---|---|---|
| `userLoggedIn` | `true` / `false` | Owner of `/dev/console` (not loginwindow or system accounts) |
| `screenUnlocked` | `true` / `false` | `CGSSessionScreenIsLocked` of the console session in `IOConsoleUsers` (checked on macOS 27.2: matches `ioreg`) |
| `onACPower` | `true` / `false` | IOKit power sources (desktops count as AC) |
| `network` | `"reachable"` or `{"host": "jamf.example.com", "port": 443}` | An address that isn't link-local; for a host a TCP connect (3 s timeout, no data sent) |
| `idleAtLeast` | `"10m"` | `HIDIdleTime` |
| `window` | `{"from": "22:00", "to": "06:00", "weekdays": ["fri"]}` | Local time; `from` > `to` spans midnight, weekdays mean the day the window starts |
| `osVersion` | `{"min": "15.4", "max": "26"}` | Numeric comparison |

### Actions

| Action | Example | Notes |
|---|---|---|
| Jamf | `{"jamf": "recon"}`, `{"jamf": "policy"}`, `{"jamf": "policy", "id": 123}`, `{"jamf": "policy", "event": "cleanCaches"}` | Fixed verbs only, no free command lines. Binary checked first |
| Script | `{"script": "/Library/Scripts/Acme/fix.sh", "as": "root", "parameters": ["a"], "sha256": "…", "timeout": "5m", "report": "fixResult"}` | Runs from a staged, hash-checked copy. `$1` `/`, `$2` computer name, `$3` console user, `$4`–`$11` parameters. `as: "user"` runs it in the console user's session with that user's rights (`launchctl asuser` + `sudo -u`); the task should have `if.userLoggedIn`. Without its own `timeout` a user script ends after 5 minutes at the latest, because other user tasks wait for it and a user can suspend it. Parameters are visible to every user while the script runs (`ps`): no secrets. With `report`, the text between `<result>` and `</result>` becomes that report value |
| Package | `{"package": "/Library/Application Support/Acme/tool.pkg", "sha256": "…", "teams": ["ABCDE12345"], "timeout": "20m", "receipt": "com.acme.tool", "version": "2.1"}` | sha256 required; `teams` requires a Developer ID Installer signature from one of them. With `receipt` (the package identifier, see `pkgutil --pkgs`) the install is skipped when that receipt is there, with `version` only when it is at least that version; the step shows `already 2.1.0` and counts as done. After an install the receipt must be there, or the step fails. See [Installing software](#installing-software) |
| Report value | `{"report": "lastInventory", "value": "{now}"}` | Placeholders `{now}` (ISO 8601), `{date}`, `{task}`, `{user}`, `{computer}`, `{brand}`, `{helpdesk}`, `{helpdeskURL}`, `{value:<key>}` (a report value, this run's first; also in notify texts) |
| Patch apps | `{"patch": ["googlechromepkg", "zoom"], "notify": "silent", "blocking": "prompt_user", "promptTimeout": "4h", "ignoreAppStore": false, "logo": "brand", "timeout": "30m", "report": "patch"}` | Runs Installomator as root for each label. Installomator must be installed already, or the task fails with `Installomator not installed`. `notify` silent/success/all, `blocking` one of Installomator's actions (ignore, quit, quit_kill, silent_fail, prompt_user, prompt_user_then_kill, prompt_user_loop, tell_user, tell_user_then_kill, kill), `logo` an Installomator logo name, `brand` (brand.icon) or a path. Installomator `eval`s its arguments, so only these options with checked values are passed. Apps in use or a user who postpones count as deferred, not failed. `report` gets e.g. `zoom updated 6.1 → 6.2; slack deferred (app in use, exit 12)`, plus `<key>_updated`, `_deferred`, `_failed` counts. Not in parallel tasks |
| Homebrew | `{"brew": "upgrade"}`, `{"brew": "upgrade", "formulae": ["jq"], "casks": ["firefox"], "greedy": true}`, `{"brew": "install", "formulae": ["git"]}`, `{"brew": "uninstall", "casks": ["x"]}`, `{"brew": "update"}`, `{"brew": "bundle", "file": "/Library/Application Support/Acme/Brewfile", "sha256": "…"}` | Homebrew must be installed already, or the task fails with `Homebrew not installed`. Runs brew as the user who owns the Homebrew folder (`/opt/homebrew`, or `/usr/local/Homebrew`), never as root, with analytics and auto-update off. `upgrade` and `bundle` run `brew update` first; `upgrade` without names upgrades everything. A Brewfile is Ruby that brew runs as that user: staged and hash-checked like a script. Casks whose installer needs an admin password fail. Not in parallel tasks. Optional `timeout` |
| Update Installomator | `{"update": "installomator", "report": "installomator"}` | Asks GitHub for Installomator's latest release; if it is newer than the installed script, downloads the pkg, checks it against the sha256 GitHub publishes for the asset and the signer team `vendors.installomator.teamID`, and installs it. Schedule weekly. ddmplus never installs Installomator for the first time: without it the task fails with `Installomator not installed` |
| Notify | `{"notify": {"title": "…", "message": "…", "subtitle": "…"}}` | Tries `vendors.notify.order`: Ratatoskr (`ratatoskr show --style banner --no-wait`, as root; its daemon finds the user), swiftDialog (`--notification`, in the user's session), `osascript display notification` (in the user's session; texts are passed as arguments, never as script code). Each tool is trust- and signature-checked. Texts may not start with `-`. Without a logged-in user only Ratatoskr can try; add `if.userLoggedIn`. `"style": "loginwindow"` asks Ratatoskr for a notice on the login window (Ratatoskr only; still a spike there). `{"notify": {"workflow": "macos-update"}}` runs `ratatoskr trigger <id>`: texts, deadline, escalation and buttons come from that Ratatoskr workflow |
| Restart service | `{"service": "restart", "label": "com.vendor.proxy", "domain": "system", "report": "proxyRestarted"}` | `launchctl kickstart -k`. `domain: "user"` restarts the job in the console user's GUI session. Labels are reverse-DNS names; `com.apple.*` and ddmplus's own jobs are refused. `validate` warns without a task `limit`. `report` receives the restart time. For a vendor's own repair script use a script action instead |
| Collect facts | `{"collect": "accounts"}`, `{"collect": "sso"}`, `{"collect": "updates"}`, `{"collect": "kerberos"}`, `{"collect": "security"}`, `{"collect": "battery"}`, `{"collect": "apps"}` | Other kinds, default prefixes `acct`, `sso`, `upd`, `krb`, `sec`, `batt`, `apps`. **security** (Apple's own tools, nothing changed): `_fileVault` (on/off/encrypting/decrypting, or `deferred`: turned on by a profile and waiting for the user; `fdesetup status`), `_sip` (on/off, `csrutil status`), `_firewall` and `_stealthMode` (on/off, `socketfilterfw`), `_gatekeeper` (on/off, `spctl --status`), `_xprotect` (XProtect version), `_bootstrapToken` (escrowed/missing/unsupported, `unknown` when not run as root; `profiles status`). **battery** (System Information): `_condition`, `_capacity` (percent of the original), `_cycles`; `none` on Macs without a battery. **apps**: `_intelOnly` (up to 15 names of apps in `/Applications` and one folder below whose main program holds Intel code only, or `none`), `_intelOnlyCount`. **accounts** (console user): `_user`, `_passwordAgeDays`, `_failedLogins`, `_lastFailedLogin` (from `dscl accountPolicyData`), `_secureToken`. **sso** (Platform SSO, `app-sso platform -s` in the user's session): `_registered`, `_extension`, `_loginType`, `_userState`, `_lastLogin`, `_tokenExpires`, `_tokenExpired`; keys, certificates and tokens are never stored. **updates** (`softwareupdate --list`, can take minutes; `validate` warns below 6h): `_count`, `_titles`, `_recommended`, `_restart`, `_major` (new major version or `no`), `_osVersion`. **kerberos** (`klist -A`, user session): `_proxy` (pac/manual/none), `_realms`, `_state` (valid/expired/none), `_expires`. **packages** (`pkg`): `_brew` (prefix or missing), `_brewOwner`, `_formulae`, `_casks` (counts from Cellar/Caskroom), `_outdated`, `_outdatedNames` (`brew outdated` as the owner), `_npmGlobal`, `_npmPackages` (name@version from the global node_modules folders of Homebrew's node, /usr/local and `~/.npm-global`; project folders are not searched), `_vscodeExtensions` (console user). **enforcement** (`enf`): the DDM software update deadline: `_state` (none/pending/past due/installed), `_version`, `_deadline` (ISO 8601), `_deadlineText` (local, e.g. "Sun 10 Jan 2027, 18:00"), `_daysLeft` (negative when past due), `_pastDueDeadline` (the padded install time after a missed deadline), `_source`. Read from softwareupdated's root-owned state (`/var/db/softwareupdate/SoftwareUpdateDDMStatePersistence.plist`); without root from `/var/log/install.log`, marked `install.log (unverified)` because any process can add lines there |
| mSCP compliance | `{"script": "/Library/Scripts/Acme/cis_lvl1_compliance.sh", "sha256": "…", "parameters": ["--check"]}` then `{"collect": "mscp", "baseline": "cis_lvl1"}` | ddmplus contains no mSCP rules: generate the compliance script for your baseline with the NIST macOS Security Compliance Project, install it with your MDM and run it with `--check` (or `--cfc`: check, fix, check). `collect mscp` then reads the results file the script writes (`/Library/Preferences/org.<baseline>.audit.plist`; exemptions there or in a managed preference for `org.<baseline>.audit` count as exempt) and reports `mscp_baseline`, `_lastCheck` (time of that file, or `never`), `_rules`, `_failed` (rules whose check did not pass and that are not exempt), `_failedRules` (sorted, comma-separated, at most 1000 characters) and `_exempt`. Format source: pages.nist.gov/macos_security ("Compliance Script Layout", "Exempting Rules"). `ddmplus collect mscp <baseline>` shows the same on the Mac |
| Collect management info | `{"collect": "management", "prefix": "mgmt"}` | Writes report values `<prefix>_collected`, `_mdmEnrolled` (userApproved/yes/no), `_mdmADE`, `_mdmServer` (host), `_mdmReachable`, `_jamfBinary` (trusted/untrusted/missing), `_jamfVersion` (Jamf.app), `_jamfServer` (from the Jamf settings), `_jamfServerMatch` (Jamf settings vs. MDM enrollment), `_jamfCheckIn` (check-in daemon loaded). Runs no vendor command. Schedule it weekly: a new interval task runs soon after it arrives (within the hour), so it also runs right after installation |
| Watchdog | `{"watchdog": "jamf", "maxRuntime": "2h", "verbs": ["policy"], "children": false, "grace": "30s", "report": "jamfRunsEnded"}` | Ends root processes of the configured jamf binary running longer than `maxRuntime`: SIGTERM, then SIGKILL after `grace`. The PID's start time is checked again before each signal. `verbs` limits it to runs like `jamf policy …`; `children` also ends what the run started (off by default: an installer stopped half-way can break software). `report` receives the number ended. Schedule it, e.g. `"when": {"every": "5m"}` |
| Check and fix | `{"remediate": {"process": {"path": "/Library/Application Support/Acme/agent", "teamID": "ACME123456"}}, "fix": [{"service": "restart", "label": "com.acme.agent"}], "report": "agentHealth"}` | Detect, fix, detect again. `remediate` takes the same tests as `if` (not `tolerate`). Passes: `compliant`, the fix doesn't run. Fails: the `fix` actions run, then the test runs again; passes now: `remediated <time>`; still failing or a fix action failed: `failed <time>: still not compliant` / `fix failed`, and the task fails (the rest is skipped, retries apply). `report` gets that text, so an MDM can group Macs by it |
| If | `{"if": {"screenUnlocked": true, "value": {"report": "values.diskFreeGB", "lessThan": 10}}, "then": […], "else": […]}` | Branches when the task reaches it, unlike the task's `if`, which waits. The test takes the condition keys above plus `value` (a report value test like `valueMatches`; values set by earlier actions of the same run count) and `internet` (below). `app`, `kerberos`, `proxy`, `file`, `package`, `log`, `process`, `extension`, `profile`, `uptime`, `diskFree`, `battery`, `admins`, `certificate`, `clock`, `script`, `tolerate` (see "Tests in `if` actions"). Either list may be empty, not both; up to 3 levels deep. A failure inside a branch stops the task |

#### Installing software
| Way | In the task | Good for |
|---|---|---|
| A Jamf policy installs it | `if` `app` is missing, then `{"jamf": "policy", "event": "installTool"}` | Mandatory software: Jamf installs and logs it, ddmplus only starts it at the right time |
| Your MDM puts the pkg on the Mac, ddmplus installs it | `{"package": "/Library/Application Support/JAMF/Waiting Room/Tool.pkg", …}` | Mandatory software that has to be installed at a certain moment, also offline |
| ddmplus downloads the vendor's pkg | `{"package": "https://…", …}` | Optional software from a public vendor address, such as Microsoft 365 or DisplayLink |

**Cached by Jamf:** a policy with the package action Cache puts the pkg into `/Library/Application Support/JAMF/Waiting Room/` under its file name
([Jamf](https://learn.jamf.com/r/en-US/jamf-pro-documentation-current/Package_Deployment)). A missing pkg fails the task
with `package not on this Mac`. ddmplus leaves the cached file there, and Jamf keeps listing it as cached. This path
hasn't been tried on a Mac managed by Jamf yet.

**Downloaded:** `teams` is required and Apple must have notarized the pkg (`not notarized` otherwise). The sha256 pins one
exact file, so the address must name a version: at an address that always serves the latest version, the hash stops
matching with the vendor's next release. For software that should stay current, use `patch`.

## Reports

```json
"reports": {
  "include": ["health", "tasks", "failures"],
  "tasks": ["monday-updates"],
  "values": [
    { "key": "diskFreeGB", "script": "/Library/Scripts/Acme/disk-free.sh", "every": "1h" },
    { "script": "/Library/Scripts/Acme/ea-filevault.sh", "every": "6h", "as": "root" }
  ]
}
```

- `include`: built-in sections (default all three). `tasks`: which tasks appear in the `tasks` section (default all).
- `values`: scripts that produce report values, run on their own schedule (as internal tasks named `report.<key>`,
  visible in `ddmplus tasks`, not in the history). A value without `key` gets a placeholder number in list order
  (`"1"`, `"2"`, …); `validate` warns because reordering renumbers it. Values that no longer appear in the
  configuration are dropped from the report.

The report is `/Library/Application Support/ddmplus/report.json`, root-owned, 0644, rewritten only when its content
changes:

```json
{
  "generated": "2026-12-23T09:14:03Z",
  "health": { "version": "0.2.0", "configOrigin": "managed", "configSHA256": "e2be…", "lastRun": "…", "lastResult": "succeeded" },
  "tasks": { "monday-updates": { "status": "succeeded", "at": "…" }, "welcome": { "status": "pending", "waitingFor": "the screen to unlock" } },
  "failures": { "count": 0, "tasks": [] },
  "values": { "diskFreeGB": "54", "1": "FileVault is On.", "lastInventory": "…" }
}
```

A task that runs or waits for other tasks keeps its last result here, so compliance rules don't change with every run;
without an earlier result it is `pending`.

Report paths (for `report get`, `valueMatches` and carriers): `health.<field>`, `failures.count`,
`tasks.<id>.status`, `values.<key>`.

## Getting values into the MDM

| MDM | Carrier | Command |
|---|---|---|
| Jamf Pro | Extension attribute (script type), runs at every inventory update | `ddmplus carrier jamf-ea values.diskFreeGB` |
| Intune | Custom attribute for macOS (data type String) | `ddmplus carrier intune-attribute health.lastResult` |
| Intune | Custom compliance: discovery script + rules JSON | `ddmplus carrier intune-compliance health.lastResult failures.count` and `ddmplus carrier intune-compliance-rules …` (edit the operands) |

The generated scripts read report.json with `plutil` only. When an inventory update is sent is up to the admin: add
`{"jamf": "recon"}` to the tasks that should report right away.

## What runs when (`ddmplus plan`)
`ddmplus plan --next 2d` lists what this Mac will run and when, computed with the agent's own rules (per-Mac jitter,
first-run spread, rollout, `atMostEvery`): pending tasks and what they wait for, retries, scheduled runs (tasks more
often than hourly in one line), then the tasks that only run on events or after other tasks, and tasks outside their
rollout with the day the Mac joins. Conditions (`if`) are checked when the time comes, so such runs say "if conditions
hold". `--json` for scripts; no root needed. ddmplus Composer shows the same for a Mac that gets the configuration now
(view **Plan**; switch the example Mac to see other jitter and rollout rings). A new interval task's first run stands in
for a regular slot less than half an interval after it, so it never runs twice within minutes.

## Support archive (`ddmplus support`)
`sudo ddmplus support` writes `/Library/Application Support/ddmplus/support/ddmplus-support-<time>.tar.gz` (root:admin
0640) with state, history, report, the local config.json and profile settings if present, the newest 20 MB of each log,
the plan for the next two days and a short summary. It stays on the Mac (collect it with your MDM's log collection,
e.g. Intune's "Collect diagnostics" path or a Jamf script). The helpdesk key, staged copies and last-valid copies
are left out; logs can contain script output, so treat the archive like the logs.

## Files on the Mac

| Path | Mode | Content |
|---|---|---|
| `/Library/Application Support/ddmplus/report.json` | 0644 | What carriers read |
| `/Library/Application Support/ddmplus/state.json` | 0644 | Scheduler state (no secrets; readable for `ddmplus tasks`) |
| `/Library/Application Support/ddmplus/history.json` | 0644 | Last 2000 task runs, short notes only |
| `/Library/Application Support/ddmplus/staging/` | 0711 | Staged copies of scripts and packages, removed after use |
| `/var/log/ddmplus.log`, `.jsonl` | root:admin 0640 | Full log including script output |

## Ending stuck jamf runs by hand

`sudo ddmplus watchdog` lists the jamf processes with their runtime. `sudo ddmplus watchdog --max 2h --verb policy
--dry-run` shows what would be ended; without `--dry-run` it ends them (same rules as the watchdog action;
`--children`, `--grace 30s`). The jamf path comes from the configuration, else the default.

## Helpdesk pause
A user can pause all ddmplus tasks for a while with a code from the helpdesk, e.g. while a policy run gets in the way of
a presentation. It is off until `HelpdeskMaxPause` is set (e.g. `"4h"`).

- Each Mac has its own random key, `/Library/Application Support/ddmplus/helpdesk.key` (root only, 0600), created by
  the agent. Escrow it like a LAPS password with an inventory script running as root, e.g. a Jamf extension attribute:
  `echo "<result>$(/usr/local/ddmplus/bin/ddmplus helpdeskKey)</result>"`.
- The helpdesk opens **Tools › Helpdesk Code…** in ddmplus Composer, pastes the Mac's key, picks the minutes and reads out
  the 8-digit code.
- The user runs `ddmplus pause 30 12345678`. The code is valid for up to 15 minutes, only for those minutes, and only
  once. After 5 wrong codes in an hour, that user's codes are refused for the rest of the hour. `ddmplus resume` ends the pause;
  any user may do that.
  As root, `ddmplus pause <minutes>` needs no code.
- While paused, no task runs (events seen during the pause don't fire afterwards), and the report shows
  `health.pausedUntil`. Requests go through `/Library/Application Support/ddmplus/requests` (root-owned, 1733: users
  can drop a file but not list or remove others'); each pass takes the oldest few of every user.

## ddmplus Composer

ddmplus Composer is a macOS app for the admin's Mac that drafts config.json: a task table with a filter, each task's flow (trigger,
wait-until, actions, if/then/else as two columns), a graph of task dependencies (green after succeeded, red after
failed), and an inspector. Every change is checked with the same loader and validator the agent uses; the status bar
says whether ddmplus would accept it. **Deploy…** copies the configuration for a Jamf Blueprint or saves a
profile for other MDMs, and names what an MDM would drop.

- Columns of the task table sort on click; this only changes the view (column # is the order in config.json).
- Right-click an action in the flow (or press Delete) to move, duplicate or delete it; right-click a card in the
  graph to duplicate, disable or delete the task.
- **Add Task › From Examples…** (or Tools) adds single tasks, with what each one needs. **Built In** are the tasks of
  the full example; **Online** reads the latest release of the public repository
  [Spectrechen/ddmplus-examples](https://github.com/Spectrechen/ddmplus-examples) when you pick it (nothing is
  fetched otherwise), checks every file against the SHA-256 in its index.json, shows the flow and the full scripts,
  and on import names the scripts you have to install with your MDM, under `/Library/Scripts/ddmplus/`.
- **Detect Vendors on This Mac…** (Configuration view, or Tools) reads paths, team IDs and versions of jamf,
  Ratatoskr, swiftDialog and Installomator and writes them into `vendors`. Installomator's team ID is not guessed.
- The notify inspector shows the texts with placeholders filled in; **Show on This Mac** shows them as you, in the
  configured order, without installing anything.
- **File › Open Configuration Delivered to This Mac** opens a copy of the configuration in the managed preferences.
- **Tools › Helpdesk Code…** makes pause codes (see [Helpdesk pause](#helpdesk-pause)).
- **Help › ddmplus Documentation** shows the admin guide and this reference.

## Internet test (`if.internet`)

For "connected, but the user's traffic doesn't get out" (a proxy, network or DNS extension that didn't load; a PAC
file whose Kerberos proxy login fails).

```json
{ "if": { "internet": "mdm" }, "then": [ … ], "else": [ … ] }
{ "if": { "internet": { "url": "mdm", "as": "user", "settle": "10s", "tries": 2, "timeout": "10s", "expect": [], "report": "internetCheck" } }, … }
```

| Key | Default | Meaning |
|---|---|---|
| `url` | `mdm` | `mdm`: the host of the MDM server in this Mac's enrollment (`profiles status -type enrollment`; works for Jamf, Intune and others). Or an `https://` URL. A vendor's own test page can answer while all other traffic fails, so the MDM server is the better target |
| `as` | `user` | `user`: ddmplus starts itself in the console user's session (`ddmplus connectivity`), so the system proxy settings, the PAC file, the user's Kerberos ticket and the network/DNS extensions apply as for the user's apps. Falls back to root when nobody is logged in. `root`: from the agent itself |
| `settle` | `10s` | Wait before each try (a new network needs a moment), at most 2m |
| `tries` | `2` | 1–5 |
| `timeout` | `10s` | Per try, 1s–1m |
| `expect` | any | HTTP statuses that count as working. Default: any answer except the proxy errors 407, 502, 503, 504 |
| `report` | | Report key that receives the last result, e.g. `ok: HTTP 403 in 42 ms (as user)` or `failed: timed out (as user, 2 tries)` |

Example (also in `Examples/config.json`): on every network change or wake, test; if it fails, restart the proxy job
once, test again, report and, if still broken, ask the user to restart. `limit.atMostEvery` keeps it from looping.

`ddmplus connectivity [--url mdm|https://…] [--timeout 10s] [--root] [--verbose]` runs the same check by hand (exit 0 =
working). It prints the account and the proxy path it used (`direct`, `PAC <url>`, `proxy host:port`); with sudo it tests
in the console user's session like the agent, `--root` tests root's own path. `--verbose` adds the MDM server, the
request, the system's error text and the rule: any HTTP answer counts except 407, 502, 503 and 504 (a 302 to a login page
or a 403 means the server answered). A check with `expect` uses only those status codes.
`ddmplus collect management|accounts|sso|updates|kerberos|enforcement|packages|security|battery|apps [user]` prints what the collect action would write.

## Tests in `if` actions

| Test | Example | Notes |
|---|---|---|
| `app` | `"/Applications/Company Portal.app"` or `{"path": "…", "minVersion": "5.2400", "teamID": "UBF8T346G9", "report": "companyPortal"}` | Installed, version from Info.plist at least `minVersion`, with `teamID` a valid signature of that team. `report` gets the version, `missing` or e.g. `5.1, needs ≥ 5.2400` |
| `process` | `{"path": "/Library/Application Support/Acme/agent", "teamID": "ACME123456", "as": "root", "report": "agentRunning"}` | A process runs from this executable and isn't suspended; with `teamID` its file must also have a valid signature of that team. With `"as": "root"` only a process running as root counts: use it for agents and daemons, because any user can start a copy (`"as": "user"`: only a user's). `report` gets `running`, `not running`, `suspended`, `running, not as root` or `running, not signed by <team>` |
| `extension` | `{"bundleID": "com.vendor.network.extension", "teamID": "ABCDE12345", "report": "proxyExtension"}` | A system extension is enabled, active and `activated enabled` (`systemextensionsctl list`). `report` gets its state, e.g. `activated waiting for user`, or `missing` |
| `profile` | `"com.acme.wifi"` or `{"identifier": "com.acme.wifi", "report": "wifiProfile"}` | A configuration profile with this identifier is installed (`profiles list`; computer-level profiles when ddmplus runs as root) |
| `uptime` | `{"moreThan": "14d", "report": "uptimeDays"}`, `{"lessThan": "1h"}` | Time since the last start. `report` gets the full days |
| `admins` | `["localadmin"]` or `{"allowed": ["localadmin"], "report": "adminAccountsExtra"}` | No other local account with a user ID above 500 is an administrator; nested groups count. `report` gets the other admins' short names, or `none` |
| `certificate` | `{"name": "Example Device Certificate", "validFor": "21d", "report": "certificateDays"}` | A certificate in the System keychain whose common name contains `name` stays valid at least `validFor` (default `21d`); of several, the one that lasts longest counts. `report` gets the full days left (negative: expired), or `missing`. Never reads private keys |
| `clock` | `{"server": "time.apple.com", "within": "270s", "report": "clockOffsetSeconds"}` | The clock differs from the time server by at most `within` (`sntp`, UDP port 123; the defaults are shown). `report` gets the difference in full seconds, or `no answer`. Doesn't set the clock |
| `diskFree` | `{"lessThanGB": 20, "report": "diskFreeGB"}`, `{"moreThanGB": 40}` | Free space on the data volume in GB (10⁹ bytes). `report` gets the number, e.g. `12.4`; this replaces the usual disk-space script |
| `battery` | `{"atLeast": 30}` | Holds on power, on Macs without a battery, or with at least this charge. Put it before long installs |
| `script` | `"/Library/Scripts/Acme/check.sh"` or `{"path": "/Library/Scripts/Acme/check.sh", "as": "user", "sha256": "…", "timeout": "1m", "report": "checkResult"}` | A check script, run like a script action (staged, hash-checked copy): holds when it exits 0. `report` gets the text between `<result>` and `</result>`, else `exit N`. Use it for what no built-in test covers |
| `kerberos` | `true`, `"CORP.ACME.EXAMPLE"` or `{"realm": "…", "minRemaining": "30m", "report": "kerberos"}` | The console user holds a ticket-granting ticket (for the realm) valid at least `minRemaining` (`klist -A` in the user's session). `report` gets `valid until …`, `expired …`, `expires soon …` or `none` |
| `proxy` | `"pac"`, `"manual"`, `"none"` | The system proxy setup: auto-config URL or WPAD, fixed proxy, or none |
| `file` | `{"path": "/Library/Preferences/com.acme.agent.plist", "key": "Server.URL", "equals": "https://agent.acme.example", "report": "agentServer"}` | A setting in a file. `format` json, plist, ini (also .cfg, .conf: `key = value`, `[section]` → `section.key`) or text, guessed from the extension. `key` is a dotted path (array items by number). Compare with `equals`, `notEquals`, `lessThan`, `greaterThan` or `matches` (regular expression; the only test for text files); with none the key only has to exist; `"exists": false` passes when the file or key is absent. Files over 1 MB are not read. `report` gets the value found (max 200 characters) or `missing`/`key missing`: report.json is readable by every user, so don't report secrets |
| `log` | `{"process": "/usr/libexec/mdmclient", "level": "error", "count": 2, "within": "30m", "report": "mdmErrors"}` | At least `count` matching messages in the last `within`, searched with `log show` (no permanent stream). Same keys as the [log event](#log-messages-log) |
| `package` | `{"npm": "chalk", "versions": ["5.6.1"], "report": "npmChalk"}`, `{"brew": "git", "minVersion": "2.47"}`, `{"cask": "firefox"}`, `{"vscode": "ms-python.python"}` | Installed, optionally in one of `versions` (exact) or at least `minVersion`. Read from files, nothing runs. Global npm packages only. `report` gets the version or `missing` |
| `tolerate` | `{"failures": 3}` or `{"failures": 3, "within": "1d"}` | With any test above: the else branch runs only on the 3rd failure in a row (or the 3rd within a day). Below that neither branch runs and the step shows `tolerated 1 of 3`. After the else branch ran, counting starts again |

Several tests in one `if` must all hold.

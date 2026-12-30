# Contributing an example

1. One task per folder: `tasks/<id>/` with `task.json`, `meta.json`, `README.md` and, if needed, `payloads/`.
   The folder name equals the task `id` (lowercase letters, digits and dashes).
2. `task.json` holds a single task object in the format of [docs/CONFIG.md](docs/CONFIG.md). Script paths are
   `payloads/<file>` and the file is in the task's own `payloads` folder.
3. `meta.json`:

   | Key | Meaning |
   |---|---|
   | `summary` | One or two sentences: what the task does and why |
   | `tags` | Lowercase words, e.g. `security`, `network`, `jamf` |
   | `mdm` | `["any"]` or the MDMs it needs, e.g. `["jamf"]`, `["intune"]` |
   | `needs` | Tools besides ddmplus, e.g. `jamf`, `installomator`, `swiftDialog`, `ratatoskr`, `homebrew` |
   | `minVersion` | Lowest ddmplus version that understands the task |
   | `status` | `draft` (not yet checked by ddmplus), `validated` (passes `ddmplus validate`) or `tested` (ran on a real Mac; add `testedOn`, e.g. "macOS 26.2, Jamf Pro 11.x, 2026-12-28") |
   | `sources` | Public pages the task is based on (vendor documentation, Apple docs, advisories) |
   | `author` | GitHub user name |

4. Run `python3 tools/build-index.py` and commit `index.json` with your change. If you have ddmplus installed, run
   `tools/validate.sh` too.

## Rules

- **Public sources only.** Base examples on public documentation, Apple's documentation and schemas, and public
  advisories, and list them in `sources`. Never decompile, disassemble or copy code from vendor agents. Don't paste
  forum posts or other people's scripts unless their licence allows it; credit them in `sources`.
- **No secrets.** No passwords, API keys, tokens, tenant URLs or company names. Use `example.com`,
  `com.example.*` and the `{brand}` / `{helpdesk}` placeholders.
- **Safe by default.** Prefer typed actions over scripts. Scripts run as root unless `"as": "user"`; keep them short,
  readable, `set -eu`, without downloads from the internet.
- **Honest status.** Without ddmplus to check it, an example is `draft`. Only the maintainer sets `validated` (after
  `tools/validate.sh`) or `tested`.
- Changes come as pull requests; the maintainer reviews every one.

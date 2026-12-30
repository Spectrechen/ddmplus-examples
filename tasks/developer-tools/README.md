# Keep developer Macs on a common Homebrew set

Installs a common set of Homebrew tools once a week, and reports the installed and outdated counts.

Change `formulae` to the tools your developers need, and add `casks` for apps. ddmplus runs Homebrew as the user who owns it, never as root. ddmplus doesn't install Homebrew: on a Mac without it the task fails with `Homebrew not installed`, so send it only to Macs that have it. Other tools stay as they are.

Apps whose installer asks for an administrator password fail: use Installomator or a package for those. To use a Brewfile instead, install it with your MDM and name its absolute path: `{"brew": "bundle", "file": "/Library/Application Support/Example/Brewfile", "sha256": "…"}`.

- Needs: Homebrew
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

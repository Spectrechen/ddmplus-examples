# Keep developer Macs on a common Homebrew set

Installs the tools in a Brewfile once a week on Macs that have Homebrew, and reports the installed and outdated counts.

Edit `payloads/Brewfile`, then put its new hash into `sha256` (`shasum -a 256 Brewfile`). ddmplus runs Homebrew as the user who owns it, never as root. Macs without Homebrew are skipped.

A Brewfile is Ruby code that runs with that user's rights, so treat changes to it like changes to a script. It only adds what is missing and upgrades what it names; other tools stay. Apps whose installer asks for an administrator password fail: use Installomator or a package for those.

- Needs: Homebrew
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

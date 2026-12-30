# Install optional software from its vendor

Downloads a vendor's package if it isn't installed in at least the version you need, checks its hash, signer and notarization, and installs it. Meant for optional software with a public download, such as Microsoft 365 or DisplayLink. For mandatory software use `cached-package` or `policy-if-missing`.

Change the address, `sha256`, `teams`, `receipt` and `version`:

- address: one that names the version. At an address that always serves the latest version, the hash stops matching with the next release
- sha256: `shasum -a 256 tool.pkg`
- team ID: `pkgutil --check-signature tool.pkg` (in brackets after the signer's name)
- receipt and version: on a Mac with the package, `pkgutil --pkgs` and `pkgutil --pkg-info <identifier>`

The hash in the example is a placeholder, so nothing is installed until you change it. The receipt says that the package was installed once, not that the app is still there: if users can delete it, test with `if` `app` instead.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

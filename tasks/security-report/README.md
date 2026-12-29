# Report the security basics

Reports FileVault, System Integrity Protection, the firewall, stealth mode, Gatekeeper and the XProtect version once a day, and one value that says whether the basics are on.

Needs no script: `collect security` asks Apple's own tools and changes nothing. `securityBasics` is `ok` when FileVault, System Integrity Protection, the firewall and Gatekeeper are on, else `check`; the details are in `sec_fileVault`, `sec_sip`, `sec_firewall`, `sec_stealthMode`, `sec_gatekeeper` and `sec_xprotect`.

While FileVault is still encrypting, the result is `check`. If your company doesn't use the firewall, take that test out. For a full baseline, see the example `mscp-results`.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

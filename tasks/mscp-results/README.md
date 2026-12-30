# Report the results of your mSCP baseline

Reads the last results of the compliance script you generated with the macOS Security Compliance Project (mSCP) and reports how many rules failed and which.

This example only reads results. It contains no rules and no compliance script: generate the script for your baseline with the project's own tools ([pages.nist.gov/macos_security](https://pages.nist.gov/macos_security/)).

To run it with ddmplus too, install your script with your MDM (owned by root, not writable by others) and add this as the first action. `--check` only checks and changes nothing:

```json
{ "script": "/Library/Scripts/Example/cis_lvl1_compliance.sh", "parameters": ["--check"], "timeout": "15m" }
```

Change `cis_lvl1` to your baseline's name. Values: `mscp_failed`, `mscp_failedRules`, `mscp_exempt`, `mscp_rules` and `mscp_lastCheck` (`never` if the script hasn't run).

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

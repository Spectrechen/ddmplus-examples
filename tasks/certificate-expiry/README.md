# Warn before a Wi-Fi or VPN certificate expires

Reports once a day how many days a certificate in the System keychain is still valid, and whether it needs attention.

Change `Example Device Certificate` to the common name (or a part of it) of the certificate your MDM or SCEP server issues. If several match, the one that lasts longest counts.

`certificateDays` is the number of full days left (negative: expired), or `missing`. `certificateState` is `ok`, `renew` (less than `validFor` left, or expired) or `missing`. Let your MDM renew the certificate, usually by sending its profile again; this task only reports. It reads certificates, never private keys.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

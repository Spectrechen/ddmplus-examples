# Remind of an expired Kerberos ticket

Checks every 2 hours in the company network whether the user has a valid Kerberos ticket, and asks them to sign in if it was missing twice in a row.

Change `dc.example.com` to a domain controller and `CORP.EXAMPLE.COM` to your realm (capital letters). The task runs only
while the domain controller answers on port 88, so nobody is bothered at home without VPN.

The text fits Apple's Kerberos Single Sign-on extension, which normally gets a ticket by itself when the network
changes. That is why one failed check is tolerated: the reminder comes after two in a row, so at most every 4 hours.
Change the text if you use another tool.

`kerberosTicket` says until when the ticket is valid, or `none`.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

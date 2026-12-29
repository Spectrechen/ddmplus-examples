# Find out why the internet doesn't work

A user starts it with `ddmplus start network-diagnosis` when something with the network is wrong. It compares the system's connection with the user's and says in a notification what to tell the helpdesk.

The difference is the useful part: if the system gets through but the user doesn't, look at the proxy, its sign-in or the network extension; if neither does, at the network itself. The helpdesk reads the same result on the Mac with `ddmplus report get values.networkDiagnosis`, also without a connection.

Set `brand.helpdesk` in your configuration, it fills `{helpdesk}`. The user needs no administrator rights.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

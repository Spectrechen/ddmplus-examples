# Check the connection to the MDM server

Reports once a day whether the MDM server answers, separately for the system and for the logged-in user, plus the state of the enrollment. The difference shows whether to look at the proxy, the sign-in or the network.

`mdmConnection` is one of:

- `ok`: both get an answer.
- `only the system gets through`: look at what applies to the user, e.g. the PAC file or the proxy login.
- `only the user gets through`: root has no way out, which stops agents and updates while the user notices nothing.
  Often a proxy that asks for the user's sign-in.
- `blocked`: neither gets an answer, although the Mac has a network.

`mdmAsRoot` and `mdmAsUser` hold the details, and the `mgmt_` values describe the enrollment. A Mac that is cut off can't
send its report until it is back online, so look at `mdmConnectionChecked` for the time. A hotel or train network with a
login page can also give a bad result for a day.

This task only reports. The example `proxy-heal` repairs a proxy agent. The test reaches the MDM server only, not Apple's
push service, which MDM commands need too.

- Needs: nothing besides ddm+
- MDM: any
- ddm+ 0.7.0 or later
- Status: draft (not yet checked by `ddmplus validate`; not yet run on a real Mac)

# Repair the proxy when the network changes

After a network change or wake, checks whether HTTPS reaches the MDM server from the user's session; if not, restarts a proxy agent, checks again and asks the user to restart if it is still broken.

Change `com.example.proxy-agent` to the launchd label of your proxy or VPN agent before you use it.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

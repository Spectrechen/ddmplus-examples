# Remind users before their Mac password gets too old

Looks at the age of the logged-in user's local password on Mondays and Thursdays and asks them to change it from day 80 on.

For companies whose password policy has a maximum age, here 90 days. Change `79` (the reminder starts one day later) and the text to your policy. Without such a policy you don't need this task.

Not for Macs where the password comes from an identity provider: there, change it at the provider. The age is reported as `acct_passwordAgeDays`; the password itself is never read.

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.7.1 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

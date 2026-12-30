# Welcome note for each user

Greets each user once with a notification, at their first login after the task arrives, and says who to ask for help.

Change the text. `{brand}` and `{helpdesk}` come from `brand` in your configuration. For a page the user has to confirm, use a Ratatoskr workflow (`{"notify": {"workflow": "…"}}`).

- Needs: nothing besides ddmplus
- MDM: any
- ddmplus 0.8.0 or later
- Status: validated (passes `ddmplus validate`; not yet run on a real Mac)

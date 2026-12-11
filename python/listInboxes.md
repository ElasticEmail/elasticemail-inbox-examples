# List inboxes

Prints every inbox the key can see, with its id and address. The other examples need one of these ids.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

## Code

```python
import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

with elasticemail_inbox.ApiClient(configuration) as client:
    inboxes = elasticemail_inbox.InboxesApi(client).list_inboxes(limit=100)
    for inbox in inboxes.data:
        print(f"{inbox.id}  {inbox.email_address}  ({inbox.display_name or 'no name'})")
```

## Run

```bash
export INBOX_API_KEY=...
python3 listInboxes.py
```

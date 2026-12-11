# Handle errors and rate limits

Reads the problem body of a failed call: its stable `code`, the `remedies` and the `request_id`. On `rate_limited` it waits for `Retry-After` and tries once more.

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
import json
import time

import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)


def list_inboxes(client):
    return elasticemail_inbox.InboxesApi(client).list_inboxes(limit=10)


with elasticemail_inbox.ApiClient(configuration) as client:
    try:
        try:
            inboxes = list_inboxes(client)
        except elasticemail_inbox.ApiException as e:
            if e.status != 429:
                raise
            time.sleep(int(e.headers.get("Retry-After", "1")))
            inboxes = list_inboxes(client)
        print(f"{len(inboxes.data)} inboxes")
    except elasticemail_inbox.ApiException as e:
        problem = json.loads(e.body or "{}")
        print(f"{e.status} {problem.get('code')}: {problem.get('detail')}")
        for remedy in problem.get("remedies", []):
            print(f"  - {remedy['summary']}")
        print(f"request_id: {problem.get('request_id')} (quote it to support)")
```

## Run

```bash
export INBOX_API_KEY=...
python3 handleErrors.py
```

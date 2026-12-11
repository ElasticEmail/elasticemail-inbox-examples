# Search messages

Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids.

**Needs:** `messages:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:read` scope |
| `QUERY` | what to search for |

## Code

```python
import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

query = os.environ["QUERY"]

with elasticemail_inbox.ApiClient(configuration) as client:
    search = elasticemail_inbox.SearchApi(client)
    results = search.search_messages(
        search_messages_request=elasticemail_inbox.SearchMessagesRequest(query=query, limit=20),
    )
    for hit in results.data:
        print(f"{hit.created_at}  {hit.subject or '(no subject)'}  conversation {hit.conversation_id}")
```

## Run

```bash
export INBOX_API_KEY=...
export QUERY=...
python3 searchMessages.py
```

# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` scope |
| `INBOX_ID` | the inbox to read |

## Code

```python
import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

inbox_id = os.environ["INBOX_ID"]

with elasticemail_inbox.ApiClient(configuration) as client:
    conversations = elasticemail_inbox.ConversationsApi(client)
    cursor = None
    while True:
        page = conversations.list_conversations(inbox_id=inbox_id, status="open", limit=50, cursor=cursor)
        for conversation in page.data:
            count = conversation.message_count
            print(f"{conversation.id}  {conversation.subject or '(no subject)'}  {count} message{'' if count == 1 else 's'}")
        if not page.has_more:
            break
        cursor = page.next_cursor
```

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
python3 listOpenConversations.py
```

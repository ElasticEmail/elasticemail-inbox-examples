# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

## Code

```python
import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

conversation_id = os.environ["CONVERSATION_ID"]

with elasticemail_inbox.ApiClient(configuration) as client:
    messages = elasticemail_inbox.MessagesApi(client)
    page = messages.list_conversation_messages(conversation_id=conversation_id, limit=100)

    first_attachment = None
    for message in page.data:
        print(f"[{message.created_at}] {message.direction} from {message.var_from}: {message.subject}")
        print((message.text or "").strip()[:200])
        if message.attachments and first_attachment is None:
            first_attachment = (message.id, message.attachments[0])

    if first_attachment:
        message_id, attachment = first_attachment
        download = messages.get_message_attachment(message_id=message_id, attachment_id=attachment.id)
        print(f"Download {download.data.filename} before {download.data.expires_at}: {download.data.download_url}")
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_ID=...
python3 readConversation.py
```

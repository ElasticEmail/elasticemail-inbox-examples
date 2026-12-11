# Reply to a message and add an internal note

Replies to a message in its thread, then adds a note that only your team sees.

**Needs:** `messages:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:write` scope |
| `MESSAGE_ID` | the message to reply to |
| `CONVERSATION_ID` | its conversation, for the note |

## Code

```python
import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

message_id = os.environ["MESSAGE_ID"]
conversation_id = os.environ["CONVERSATION_ID"]

with elasticemail_inbox.ApiClient(configuration) as client:
    messages = elasticemail_inbox.MessagesApi(client)

    reply = messages.reply_to_message(
        message_id=message_id,
        reply_to_message_request=elasticemail_inbox.ReplyToMessageRequest(
            text="Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.",
        ),
    )
    print(f"Replied: {reply.data.id}")

    note = messages.add_note(
        conversation_id=conversation_id,
        add_note_request=elasticemail_inbox.AddNoteRequest(text="Refund issued in Stripe, ticket can close."),
    )
    print(f"Note added: {note.data.id}")
```

## Run

```bash
export INBOX_API_KEY=...
export MESSAGE_ID=...
export CONVERSATION_ID=...
python3 replyAndAddNote.py
```

# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

## Code

```python
import uuid

import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

inbox_id = os.environ["INBOX_ID"]
to_address = os.environ["TO_ADDRESS"]

# One key per email. Reuse it only to retry this same send.
idempotency_key = str(uuid.uuid4())

with elasticemail_inbox.ApiClient(configuration) as client:
    messages = elasticemail_inbox.MessagesApi(client)
    sent = messages.send_email(
        inbox_id=inbox_id,
        send_email_request=elasticemail_inbox.SendEmailRequest(
            to=[to_address],
            subject="Your order has shipped",
            text="Hi, your order A-1042 is on its way.",
        ),
        idempotency_key=idempotency_key,
    )
    print(f"Sent message {sent.data.id} in conversation {sent.data.conversation_id} ({sent.data.status})")
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
python3 sendEmail.py
```

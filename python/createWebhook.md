# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `webhooks:write` scope |
| `WEBHOOK_URL` | your public https endpoint |

## Code

```python
import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

url = os.environ["WEBHOOK_URL"]

with elasticemail_inbox.ApiClient(configuration) as client:
    webhooks = elasticemail_inbox.WebhooksApi(client)
    created = webhooks.create_webhook(
        create_webhook_request=elasticemail_inbox.CreateWebhookRequest(
            url=url,
            event_types=["message.received", "message.failed"],
            description="Order desk",
        ),
    )
    print(f"Webhook {created.data.id} created.")
    # Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.py.
    print(f"Signing secret: {created.data.secret}")
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
python3 createWebhook.py
```

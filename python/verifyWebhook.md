# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with any scope (this example only uses the webhook secret) |
| `INBOX_WEBHOOK_SECRET` | the `whsec_…` secret from createWebhook |

## Code

```python
import json
import os
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

from elasticemail_inbox.webhooks import verify_webhook

secret = os.environ.get("INBOX_WEBHOOK_SECRET")
if not secret:
    sys.exit("Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.")

seen_ids = set()  # use a database in production: deliveries can repeat


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        raw_body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        if not verify_webhook(secret, self.headers, raw_body):
            self.send_response(401)
            self.end_headers()
            return

        event = json.loads(raw_body)
        if event["id"] not in seen_ids:
            seen_ids.add(event["id"])
            print(f"{event['type']} for inbox {event.get('inbox_id')}")

        self.send_response(204)
        self.end_headers()


HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
python3 verifyWebhook.py
```

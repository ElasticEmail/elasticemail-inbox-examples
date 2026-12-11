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

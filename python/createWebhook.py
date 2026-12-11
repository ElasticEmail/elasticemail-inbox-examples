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

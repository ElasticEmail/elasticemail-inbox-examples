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

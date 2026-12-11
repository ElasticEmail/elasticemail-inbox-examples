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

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

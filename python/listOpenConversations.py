import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

inbox_id = os.environ["INBOX_ID"]

with elasticemail_inbox.ApiClient(configuration) as client:
    conversations = elasticemail_inbox.ConversationsApi(client)
    cursor = None
    while True:
        page = conversations.list_conversations(inbox_id=inbox_id, status="open", limit=50, cursor=cursor)
        for conversation in page.data:
            count = conversation.message_count
            print(f"{conversation.id}  {conversation.subject or '(no subject)'}  {count} message{'' if count == 1 else 's'}")
        if not page.has_more:
            break
        cursor = page.next_cursor

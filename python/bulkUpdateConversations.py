import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

conversation_ids = [i.strip() for i in os.environ["CONVERSATION_IDS"].split(",") if i.strip()]
assignee_id = os.environ["ASSIGNEE_ID"]

with elasticemail_inbox.ApiClient(configuration) as client:
    conversations = elasticemail_inbox.ConversationsApi(client)
    result = conversations.batch_update_conversations(
        batch_update_conversations_request=elasticemail_inbox.BatchUpdateConversationsRequest(
            conversation_ids=conversation_ids,
            assignee_id=assignee_id,
            status="closed",
        ),
    )
    print(f"Updated {result.data.succeeded} of {len(conversation_ids)}")
    for failure in result.data.failed:
        print(f"  {failure.conversation_id}: {failure.code}")

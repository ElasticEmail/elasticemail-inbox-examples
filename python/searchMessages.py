import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

query = os.environ["QUERY"]

with elasticemail_inbox.ApiClient(configuration) as client:
    search = elasticemail_inbox.SearchApi(client)
    results = search.search_messages(
        search_messages_request=elasticemail_inbox.SearchMessagesRequest(query=query, limit=20),
    )
    for hit in results.data:
        print(f"{hit.created_at}  {hit.subject or '(no subject)'}  conversation {hit.conversation_id}")

import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

with elasticemail_inbox.ApiClient(configuration) as client:
    inboxes = elasticemail_inbox.InboxesApi(client).list_inboxes(limit=100)
    for inbox in inboxes.data:
        print(f"{inbox.id}  {inbox.email_address}  ({inbox.display_name or 'no name'})")

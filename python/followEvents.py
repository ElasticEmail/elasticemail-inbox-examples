import os
import sys

import elasticemail_inbox

api_key = os.environ.get("INBOX_API_KEY")
if not api_key:
    sys.exit("Set INBOX_API_KEY to an Elastic Email Inbox API key.")
configuration = elasticemail_inbox.Configuration(access_token=api_key)

consumer = os.environ.get("CONSUMER", "example-reader")

with elasticemail_inbox.ApiClient(configuration) as client:
    events = elasticemail_inbox.EventsApi(client)

    try:
        after = events.get_event_checkpoint(consumer=consumer).data.cursor
    except elasticemail_inbox.ApiException as e:
        if e.status != 404:
            raise
        after = None  # first run: start at the oldest event still kept (30 days)

    while True:
        # Holds up to 30 seconds when there is nothing new.
        page = events.list_events(after=after, limit=100, wait=30)
        for event in page.data:
            item = event.actual_instance
            print(f"{item.created_at}  {item.type}  {item.id}")
        if page.next_cursor:
            after = page.next_cursor
            events.put_event_checkpoint(
                consumer=consumer,
                put_event_checkpoint_request=elasticemail_inbox.PutEventCheckpointRequest(cursor=after),
            )

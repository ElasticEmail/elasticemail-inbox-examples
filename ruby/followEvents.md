# Follow the event feed

Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL.

**Needs:** `events:subscribe` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `events:subscribe` scope |
| `CONSUMER` | a name for this reader's checkpoint |

## Code

```ruby
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

consumer = ENV.fetch('CONSUMER', 'example-reader')

events = ElasticEmailInbox::EventsApi.new

after =
  begin
    events.get_event_checkpoint(consumer).data.cursor
  rescue ElasticEmailInbox::ApiError => e
    raise unless e.code == 404

    nil # first run: start at the oldest event still kept (30 days)
  end

loop do
  # Holds up to 30 seconds when there is nothing new.
  page = events.list_events(after: after, limit: 100, wait: 30)
  page.data.each do |event|
    puts "#{event.created_at}  #{event.type}  #{event.id}"
  end
  next unless page.next_cursor

  after = page.next_cursor
  events.put_event_checkpoint(consumer, ElasticEmailInbox::PutEventCheckpointRequest.new(cursor: after))
end
```

## Run

```bash
export INBOX_API_KEY=...
export CONSUMER=...
ruby followEvents.rb
```

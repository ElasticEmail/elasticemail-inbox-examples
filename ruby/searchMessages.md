# Search messages

Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids.

**Needs:** `messages:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:read` scope |
| `QUERY` | what to search for |

## Code

```ruby
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

query = ENV.fetch('QUERY')

search = ElasticEmailInbox::SearchApi.new
results = search.search_messages(ElasticEmailInbox::SearchMessagesRequest.new(query: query, limit: 20))
results.data.each do |hit|
  puts "#{hit.created_at}  #{hit.subject || '(no subject)'}  conversation #{hit.conversation_id}"
end
```

## Run

```bash
export INBOX_API_KEY=...
export QUERY=...
ruby searchMessages.rb
```

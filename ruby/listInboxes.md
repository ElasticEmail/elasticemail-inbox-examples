# List inboxes

Prints every inbox the key can see, with its id and address. The other examples need one of these ids.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

## Code

```ruby
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

inboxes = ElasticEmailInbox::InboxesApi.new.list_inboxes(limit: 100)
inboxes.data.each do |inbox|
  puts "#{inbox.id}  #{inbox.email_address}  (#{inbox.display_name || 'no name'})"
end
```

## Run

```bash
export INBOX_API_KEY=...
ruby listInboxes.rb
```

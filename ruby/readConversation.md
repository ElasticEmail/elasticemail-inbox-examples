# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

## Code

```ruby
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

conversation_id = ENV.fetch('CONVERSATION_ID')

messages = ElasticEmailInbox::MessagesApi.new
page = messages.list_conversation_messages(conversation_id, limit: 100)

first_attachment = nil
page.data.each do |message|
  puts "[#{message.created_at}] #{message.direction} from #{message.from}: #{message.subject}"
  puts message.text.to_s.strip[0, 200]
  first_attachment ||= [message.id, message.attachments.first] if message.attachments&.any?
end

if first_attachment
  message_id, attachment = first_attachment
  download = messages.get_message_attachment(message_id, attachment.id).data
  puts "Download #{download.filename} before #{download.expires_at}: #{download.download_url}"
end
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_ID=...
ruby readConversation.rb
```

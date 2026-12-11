# Reply to a message and add an internal note

Replies to a message in its thread, then adds a note that only your team sees.

**Needs:** `messages:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:write` scope |
| `MESSAGE_ID` | the message to reply to |
| `CONVERSATION_ID` | its conversation, for the note |

## Code

```ruby
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

message_id = ENV.fetch('MESSAGE_ID')
conversation_id = ENV.fetch('CONVERSATION_ID')

messages = ElasticEmailInbox::MessagesApi.new

reply = messages.reply_to_message(
  message_id,
  reply_to_message_request: ElasticEmailInbox::ReplyToMessageRequest.new(
    text: "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days."
  )
)
puts "Replied: #{reply.data.id}"

note = messages.add_note(
  conversation_id,
  add_note_request: ElasticEmailInbox::AddNoteRequest.new(text: 'Refund issued in Stripe, ticket can close.')
)
puts "Note added: #{note.data.id}"
```

## Run

```bash
export INBOX_API_KEY=...
export MESSAGE_ID=...
export CONVERSATION_ID=...
ruby replyAndAddNote.rb
```

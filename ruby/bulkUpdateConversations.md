# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

## Code

```ruby
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

conversation_ids = ENV.fetch('CONVERSATION_IDS').split(',').map(&:strip).reject(&:empty?)
assignee_id = ENV.fetch('ASSIGNEE_ID')

conversations = ElasticEmailInbox::ConversationsApi.new
result = conversations.batch_update_conversations(
  ElasticEmailInbox::BatchUpdateConversationsRequest.new(
    conversation_ids: conversation_ids,
    assignee_id: assignee_id,
    status: 'closed'
  )
).data
puts "Updated #{result.succeeded} of #{conversation_ids.size}"
result.failed.each do |failure|
  puts "  #{failure.conversation_id}: #{failure.code}"
end
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
ruby bulkUpdateConversations.rb
```

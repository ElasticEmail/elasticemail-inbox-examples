# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `webhooks:write` scope |
| `WEBHOOK_URL` | your public https endpoint |

## Code

```ruby
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

url = ENV.fetch('WEBHOOK_URL')

webhooks = ElasticEmailInbox::WebhooksApi.new
created = webhooks.create_webhook(
  ElasticEmailInbox::CreateWebhookRequest.new(
    url: url,
    event_types: ['message.received', 'message.failed'],
    description: 'Order desk'
  )
).data
puts "Webhook #{created.id} created."
# Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.rb.
puts "Signing secret: #{created.secret}"
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
ruby createWebhook.rb
```

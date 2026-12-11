# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with any scope (this example only uses the webhook secret) |
| `INBOX_WEBHOOK_SECRET` | the `whsec_…` secret from createWebhook |

## Code

```ruby
require 'json'
require 'webrick' # gem install webrick (Ruby 3.0 and later don't bundle it)
require 'ElasticEmailInbox/webhooks'

secret = ENV['INBOX_WEBHOOK_SECRET']
abort 'Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.' if secret.to_s.empty?

seen_ids = {} # use a database in production: deliveries can repeat

server = WEBrick::HTTPServer.new(BindAddress: '0.0.0.0', Port: 8080)
server.mount_proc '/' do |request, response|
  if request.request_method != 'POST'
    response.status = 405
    next
  end

  raw_body = request.body || ''
  unless ElasticEmailInbox::Webhooks.verify(secret, request.header, raw_body)
    response.status = 401
    next
  end

  event = JSON.parse(raw_body)
  unless seen_ids.key?(event['id'])
    seen_ids[event['id']] = true
    puts "#{event['type']} for inbox #{event['inbox_id']}"
  end
  response.status = 204
end

trap('INT') { server.shutdown }
server.start
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
ruby verifyWebhook.rb
```

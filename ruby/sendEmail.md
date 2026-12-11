# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

## Code

```ruby
require 'securerandom'
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

inbox_id = ENV.fetch('INBOX_ID')
to_address = ENV.fetch('TO_ADDRESS')

# One key per email. Reuse it only to retry this same send.
idempotency_key = SecureRandom.uuid

messages = ElasticEmailInbox::MessagesApi.new
sent = messages.send_email(
  inbox_id,
  ElasticEmailInbox::SendEmailRequest.new(
    to: [to_address],
    subject: 'Your order has shipped',
    text: 'Hi, your order A-1042 is on its way.'
  ),
  idempotency_key: idempotency_key
).data
puts "Sent message #{sent.id} in conversation #{sent.conversation_id} (#{sent.status})"
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
ruby sendEmail.rb
```

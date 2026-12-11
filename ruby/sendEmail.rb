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

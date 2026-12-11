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

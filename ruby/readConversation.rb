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

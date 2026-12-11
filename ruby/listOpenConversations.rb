require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

inbox_id = ENV.fetch('INBOX_ID')

conversations = ElasticEmailInbox::ConversationsApi.new
cursor = nil
loop do
  page = conversations.list_conversations(inbox_id: inbox_id, status: 'open', limit: 50, cursor: cursor)
  page.data.each do |conversation|
    count = conversation.message_count
    puts "#{conversation.id}  #{conversation.subject || '(no subject)'}  #{count} message#{count == 1 ? '' : 's'}"
  end
  break unless page.has_more

  cursor = page.next_cursor
end

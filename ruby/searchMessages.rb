require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

query = ENV.fetch('QUERY')

search = ElasticEmailInbox::SearchApi.new
results = search.search_messages(ElasticEmailInbox::SearchMessagesRequest.new(query: query, limit: 20))
results.data.each do |hit|
  puts "#{hit.created_at}  #{hit.subject || '(no subject)'}  conversation #{hit.conversation_id}"
end

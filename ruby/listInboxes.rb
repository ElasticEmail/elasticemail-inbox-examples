require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

inboxes = ElasticEmailInbox::InboxesApi.new.list_inboxes(limit: 100)
inboxes.data.each do |inbox|
  puts "#{inbox.id}  #{inbox.email_address}  (#{inbox.display_name || 'no name'})"
end

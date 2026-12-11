require 'json'
require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

inboxes = ElasticEmailInbox::InboxesApi.new

begin
  begin
    page = inboxes.list_inboxes(limit: 10)
  rescue ElasticEmailInbox::ApiError => e
    raise unless e.code == 429

    sleep((e.response_headers['Retry-After'] || 1).to_i)
    page = inboxes.list_inboxes(limit: 10)
  end
  puts "#{page.data.size} inboxes"
rescue ElasticEmailInbox::ApiError => e
  problem = JSON.parse(e.response_body.to_s) rescue {}
  puts "#{e.code} #{problem['code']}: #{problem['detail']}"
  (problem['remedies'] || []).each { |remedy| puts "  - #{remedy['summary']}" }
  puts "request_id: #{problem['request_id']} (quote it to support)"
end

require 'ElasticEmailInbox'

api_key = ENV['INBOX_API_KEY']
abort 'Set INBOX_API_KEY to an Elastic Email Inbox API key.' if api_key.to_s.empty?
ElasticEmailInbox.configure { |config| config.access_token = api_key }

conversation_ids = ENV.fetch('CONVERSATION_IDS').split(',').map(&:strip).reject(&:empty?)
assignee_id = ENV.fetch('ASSIGNEE_ID')

conversations = ElasticEmailInbox::ConversationsApi.new
result = conversations.batch_update_conversations(
  ElasticEmailInbox::BatchUpdateConversationsRequest.new(
    conversation_ids: conversation_ids,
    assignee_id: assignee_id,
    status: 'closed'
  )
).data
puts "Updated #{result.succeeded} of #{conversation_ids.size}"
result.failed.each do |failure|
  puts "  #{failure.conversation_id}: #{failure.code}"
end

use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::ConversationsApi;
use ElasticEmailInbox::Object::BatchUpdateConversationsRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my @conversation_ids = grep { length } map { s/^\s+|\s+$//g; $_ } split /,/, ($ENV{CONVERSATION_IDS} // '');
my $assignee_id = $ENV{ASSIGNEE_ID} or die "Set ASSIGNEE_ID.\n";

my $conversations = ElasticEmailInbox::ConversationsApi->new($client);
my $result = $conversations->batch_update_conversations(
    batch_update_conversations_request => ElasticEmailInbox::Object::BatchUpdateConversationsRequest->new(
        conversation_ids => \@conversation_ids,
        assignee_id => $assignee_id,
        status => 'closed',
    ),
)->data;
printf "Updated %d of %d\n", $result->succeeded, scalar @conversation_ids;
for my $failure (@{ $result->failed }) {
    printf "  %s: %s\n", $failure->conversation_id, $failure->code;
}

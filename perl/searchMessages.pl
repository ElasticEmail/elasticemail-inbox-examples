use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::SearchApi;
use ElasticEmailInbox::Object::SearchMessagesRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $query = $ENV{QUERY} or die "Set QUERY.\n";

my $search = ElasticEmailInbox::SearchApi->new($client);
my $results = $search->search_messages(
    search_messages_request => ElasticEmailInbox::Object::SearchMessagesRequest->new(query => $query, limit => 20),
);
for my $hit (@{ $results->data }) {
    printf "%s  %s  conversation %s\n", $hit->created_at, $hit->subject // '(no subject)', $hit->conversation_id;
}

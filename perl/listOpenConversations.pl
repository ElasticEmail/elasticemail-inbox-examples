use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::ConversationsApi;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $inbox_id = $ENV{INBOX_ID} or die "Set INBOX_ID.\n";

my $conversations = ElasticEmailInbox::ConversationsApi->new($client);
my %paging = (limit => 50);
while (1) {
    my $page = $conversations->list_conversations(inbox_id => $inbox_id, status => 'open', %paging);
    for my $conversation (@{ $page->data }) {
        my $count = $conversation->message_count;
        printf "%s  %s  %d message%s\n",
            $conversation->id, $conversation->subject // '(no subject)', $count, $count == 1 ? '' : 's';
    }
    last unless $page->has_more;
    $paging{cursor} = $page->next_cursor;
}

use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::EventsApi;
use ElasticEmailInbox::Object::PutEventCheckpointRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $consumer = $ENV{CONSUMER} // 'example-reader';

my $events = ElasticEmailInbox::EventsApi->new($client);

my %position;
eval {
    %position = (after => $events->get_event_checkpoint(consumer => $consumer)->data->cursor);
    1;
} or do {
    die $@ unless $@ =~ /^API Exception\(404\)/;
    # first run: start at the oldest event still kept (30 days)
};

while (1) {
    # Holds up to 30 seconds when there is nothing new.
    my $page = $events->list_events(%position, limit => 100, wait => 30);
    for my $event (@{ $page->data }) {
        printf "%s  %s  %s\n", $event->created_at, $event->type, $event->id;
    }
    if ($page->next_cursor) {
        %position = (after => $page->next_cursor);
        $events->put_event_checkpoint(
            consumer => $consumer,
            put_event_checkpoint_request =>
                ElasticEmailInbox::Object::PutEventCheckpointRequest->new(cursor => $page->next_cursor),
        );
    }
}

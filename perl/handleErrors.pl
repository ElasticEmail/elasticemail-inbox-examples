use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::InboxesApi;
use JSON qw(decode_json);

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

# A failed call dies with "API Exception(<status>): <reason>" and the problem JSON. Response headers
# aren't in the message, so keep the last response to read Retry-After.
my $last_response;
$client->{ua}->add_handler(response_done => sub { $last_response = shift; return });

my $inboxes = ElasticEmailInbox::InboxesApi->new($client);

my $page = eval { $inboxes->list_inboxes(limit => 10) };
if (!$page && $@ =~ /^API Exception\(429\)/) {
    sleep($last_response->header('Retry-After') || 1);
    $page = eval { $inboxes->list_inboxes(limit => 10) };
}

if ($page) {
    printf "%d inboxes\n", scalar @{ $page->data };
}
else {
    my ($status, $body) = $@ =~ /^API Exception\((\d+)\):[^\n]*\n(.*\})/s or die $@;
    my $problem = eval { decode_json($body) } || {};
    printf "%s %s: %s\n", $status, $problem->{code} // '', $problem->{detail} // '';
    printf "  - %s\n", $_->{summary} for @{ $problem->{remedies} || [] };
    printf "request_id: %s (quote it to support)\n", $problem->{request_id} // '';
}

use strict;
use warnings;

use HTTP::Status qw(HTTP_NO_CONTENT HTTP_UNAUTHORIZED HTTP_METHOD_NOT_ALLOWED);
use JSON qw(decode_json);
use ElasticEmailInbox::Webhooks qw(verify_webhook);

my $secret = $ENV{INBOX_WEBHOOK_SECRET}
    or die "Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.\n";

# HTTP::Daemon isn't an SDK dependency: install it with `cpanm HTTP::Daemon`.
eval { require HTTP::Daemon; 1 } or die "This example needs HTTP::Daemon: cpanm HTTP::Daemon\n";

my %seen_ids;    # use a database in production: deliveries can repeat

my $daemon = HTTP::Daemon->new(LocalAddr => '0.0.0.0', LocalPort => 8080, ReuseAddr => 1) or die "Can't listen: $!\n";
while (my $connection = $daemon->accept) {
    while (my $request = $connection->get_request) {
        if ($request->method ne 'POST') {
            $connection->send_error(HTTP_METHOD_NOT_ALLOWED);
            next;
        }
        my $raw_body = $request->content;    # bytes, as received
        if (!verify_webhook($secret, $request->headers, $raw_body)) {
            $connection->send_error(HTTP_UNAUTHORIZED);
            next;
        }

        my $event = decode_json($raw_body);
        if (!$seen_ids{ $event->{id} }++) {
            printf "%s for inbox %s\n", $event->{type}, $event->{inbox_id} // '-';
        }
        $connection->send_status_line(HTTP_NO_CONTENT);
        $connection->send_crlf;
    }
    $connection->close;
}

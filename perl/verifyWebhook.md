# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Perl 5.10 or later with [cpanm](https://metacpan.org/pod/App::cpanminus). The Inbox Perl SDK installs from its repository. From this folder:

```bash
git clone https://github.com/ElasticEmail/elasticemail-inbox-perl.git
(cd elasticemail-inbox-perl && cpanm --installdeps .)
```

`verifyWebhook.pl` also needs `cpanm HTTP::Daemon`.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with any scope (this example only uses the webhook secret) |
| `INBOX_WEBHOOK_SECRET` | the `whsec_…` secret from createWebhook |

## Code

```perl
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
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
perl -Ielasticemail-inbox-perl/lib verifyWebhook.pl
```

# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

## Code

```perl
use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::MessagesApi;
use ElasticEmailInbox::Object::SendEmailRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $inbox_id = $ENV{INBOX_ID} or die "Set INBOX_ID.\n";
my $to_address = $ENV{TO_ADDRESS} or die "Set TO_ADDRESS.\n";

# One key per email. Reuse it only to retry this same send.
my $idempotency_key = join '', map { sprintf '%02x', int rand 256 } 1 .. 16;

my $messages = ElasticEmailInbox::MessagesApi->new($client);
my $sent = $messages->send_email(
    inbox_id => $inbox_id,
    send_email_request => ElasticEmailInbox::Object::SendEmailRequest->new(
        to => [$to_address],
        subject => 'Your order has shipped',
        text => 'Hi, your order A-1042 is on its way.',
    ),
    idempotency_key => $idempotency_key,
)->data;
printf "Sent message %s in conversation %s (%s)\n", $sent->id, $sent->conversation_id, $sent->status;
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
perl -Ielasticemail-inbox-perl/lib sendEmail.pl
```

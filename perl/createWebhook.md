# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `webhooks:write` scope |
| `WEBHOOK_URL` | your public https endpoint |

## Code

```perl
use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::WebhooksApi;
use ElasticEmailInbox::Object::CreateWebhookRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $url = $ENV{WEBHOOK_URL} or die "Set WEBHOOK_URL.\n";

my $webhooks = ElasticEmailInbox::WebhooksApi->new($client);
my $created = $webhooks->create_webhook(
    create_webhook_request => ElasticEmailInbox::Object::CreateWebhookRequest->new(
        url => $url,
        event_types => ['message.received', 'message.failed'],
        description => 'Order desk',
    ),
)->data;
printf "Webhook %s created.\n", $created->id;
# Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.pl.
printf "Signing secret: %s\n", $created->secret;
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
perl -Ielasticemail-inbox-perl/lib createWebhook.pl
```

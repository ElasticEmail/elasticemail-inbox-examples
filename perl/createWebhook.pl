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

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

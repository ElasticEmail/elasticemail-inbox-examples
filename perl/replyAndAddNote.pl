use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::MessagesApi;
use ElasticEmailInbox::Object::AddNoteRequest;
use ElasticEmailInbox::Object::ReplyToMessageRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $message_id = $ENV{MESSAGE_ID} or die "Set MESSAGE_ID.\n";
my $conversation_id = $ENV{CONVERSATION_ID} or die "Set CONVERSATION_ID.\n";

my $messages = ElasticEmailInbox::MessagesApi->new($client);

my $reply = $messages->reply_to_message(
    message_id => $message_id,
    reply_to_message_request => ElasticEmailInbox::Object::ReplyToMessageRequest->new(
        text => "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.",
    ),
);
printf "Replied: %s\n", $reply->data->id;

my $note = $messages->add_note(
    conversation_id => $conversation_id,
    add_note_request => ElasticEmailInbox::Object::AddNoteRequest->new(
        text => 'Refund issued in Stripe, ticket can close.',
    ),
);
printf "Note added: %s\n", $note->data->id;

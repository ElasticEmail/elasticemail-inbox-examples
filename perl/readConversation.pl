use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::MessagesApi;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $conversation_id = $ENV{CONVERSATION_ID} or die "Set CONVERSATION_ID.\n";

my $messages = ElasticEmailInbox::MessagesApi->new($client);
my $page = $messages->list_conversation_messages(conversation_id => $conversation_id, limit => 100);

my ($message_id, $attachment);
for my $message (@{ $page->data }) {
    printf "[%s] %s from %s: %s\n",
        $message->created_at, $message->direction, $message->from // '', $message->subject // '';
    my $text = $message->text // '';
    $text =~ s/\A\s+|\s+\z//g;
    print substr($text, 0, 200), "\n";
    if (!$attachment && @{ $message->attachments || [] }) {
        ($message_id, $attachment) = ($message->id, $message->attachments->[0]);
    }
}

if ($attachment) {
    my $download = $messages->get_message_attachment(
        message_id => $message_id, attachment_id => $attachment->id,
    )->data;
    printf "Download %s before %s: %s\n", $download->filename, $download->expires_at, $download->download_url;
}

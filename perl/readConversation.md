# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

## Code

```perl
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
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_ID=...
perl -Ielasticemail-inbox-perl/lib readConversation.pl
```

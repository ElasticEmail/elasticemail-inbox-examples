# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `conversations:read` scope |
| `INBOX_ID` | the inbox to read |

## Code

```perl
use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::ConversationsApi;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $inbox_id = $ENV{INBOX_ID} or die "Set INBOX_ID.\n";

my $conversations = ElasticEmailInbox::ConversationsApi->new($client);
my %paging = (limit => 50);
while (1) {
    my $page = $conversations->list_conversations(inbox_id => $inbox_id, status => 'open', %paging);
    for my $conversation (@{ $page->data }) {
        my $count = $conversation->message_count;
        printf "%s  %s  %d message%s\n",
            $conversation->id, $conversation->subject // '(no subject)', $count, $count == 1 ? '' : 's';
    }
    last unless $page->has_more;
    $paging{cursor} = $page->next_cursor;
}
```

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
perl -Ielasticemail-inbox-perl/lib listOpenConversations.pl
```

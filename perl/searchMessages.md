# Search messages

Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids.

**Needs:** `messages:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `messages:read` scope |
| `QUERY` | what to search for |

## Code

```perl
use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::SearchApi;
use ElasticEmailInbox::Object::SearchMessagesRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my $query = $ENV{QUERY} or die "Set QUERY.\n";

my $search = ElasticEmailInbox::SearchApi->new($client);
my $results = $search->search_messages(
    search_messages_request => ElasticEmailInbox::Object::SearchMessagesRequest->new(query => $query, limit => 20),
);
for my $hit (@{ $results->data }) {
    printf "%s  %s  conversation %s\n", $hit->created_at, $hit->subject // '(no subject)', $hit->conversation_id;
}
```

## Run

```bash
export INBOX_API_KEY=...
export QUERY=...
perl -Ielasticemail-inbox-perl/lib searchMessages.pl
```

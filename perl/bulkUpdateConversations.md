# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

## Code

```perl
use strict;
use warnings;

use ElasticEmailInbox::ApiClient;
use ElasticEmailInbox::ConversationsApi;
use ElasticEmailInbox::Object::BatchUpdateConversationsRequest;

my $api_key = $ENV{INBOX_API_KEY} or die "Set INBOX_API_KEY to an Elastic Email Inbox API key.\n";
my $client = ElasticEmailInbox::ApiClient->new(access_token => $api_key);

my @conversation_ids = grep { length } map { s/^\s+|\s+$//g; $_ } split /,/, ($ENV{CONVERSATION_IDS} // '');
my $assignee_id = $ENV{ASSIGNEE_ID} or die "Set ASSIGNEE_ID.\n";

my $conversations = ElasticEmailInbox::ConversationsApi->new($client);
my $result = $conversations->batch_update_conversations(
    batch_update_conversations_request => ElasticEmailInbox::Object::BatchUpdateConversationsRequest->new(
        conversation_ids => \@conversation_ids,
        assignee_id => $assignee_id,
        status => 'closed',
    ),
)->data;
printf "Updated %d of %d\n", $result->succeeded, scalar @conversation_ids;
for my $failure (@{ $result->failed }) {
    printf "  %s: %s\n", $failure->conversation_id, $failure->code;
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
perl -Ielasticemail-inbox-perl/lib bulkUpdateConversations.pl
```

# Elastic Email Inbox Perl examples

These use the [Inbox Perl SDK](https://github.com/ElasticEmail/elasticemail-inbox-perl). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Perl 5.10 or later with [cpanm](https://metacpan.org/pod/App::cpanminus). The Inbox Perl SDK installs from its repository. From this folder:

```bash
git clone https://github.com/ElasticEmail/elasticemail-inbox-perl.git
(cd elasticemail-inbox-perl && cpanm --installdeps .)
```

`verifyWebhook.pl` also needs `cpanm HTTP::Daemon`.

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.pl` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.pl` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.pl` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.pl` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.pl` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.pl` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.pl` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.pl` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.pl` | none |
| [Follow the event feed](followEvents.md) | `followEvents.pl` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.pl` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.pl` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
perl -Ielasticemail-inbox-perl/lib listInboxes.pl
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

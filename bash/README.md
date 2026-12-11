# Elastic Email Inbox Bash examples

These use the [Inbox Bash SDK](https://github.com/ElasticEmail/elasticemail-inbox-bash). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Bash 4.3 or later, cURL and [jq](https://jqlang.org). From this folder: download the client, and the webhook helper that `verifyWebhook.sh` uses:

```bash
curl -fsSLO https://github.com/ElasticEmail/elasticemail-inbox-bash/releases/latest/download/ElasticEmailInbox
chmod u+x ElasticEmailInbox
curl -fsSLO https://raw.githubusercontent.com/ElasticEmail/elasticemail-inbox-bash/master/webhooks.sh
```

`verifyWebhook.sh` also needs socat and OpenSSL.

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.sh` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.sh` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.sh` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.sh` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.sh` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.sh` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.sh` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.sh` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.sh` | none |
| [Follow the event feed](followEvents.md) | `followEvents.sh` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.sh` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.sh` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
bash listInboxes.sh
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

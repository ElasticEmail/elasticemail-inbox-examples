# Elastic Email Inbox JavaScript examples

These use the [Inbox JavaScript SDK](https://github.com/ElasticEmail/elasticemail-inbox-js). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.js` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.js` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.js` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.js` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.js` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.js` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.js` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.js` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.js` | none |
| [Follow the event feed](followEvents.md) | `followEvents.js` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.js` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.js` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
node listInboxes.js
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

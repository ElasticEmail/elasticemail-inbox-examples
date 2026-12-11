# Elastic Email Inbox TypeScript examples

These use the [Inbox TypeScript SDK](https://github.com/ElasticEmail/elasticemail-inbox-ts-axios). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.ts` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.ts` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.ts` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.ts` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.ts` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.ts` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.ts` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.ts` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.ts` | none |
| [Follow the event feed](followEvents.md) | `followEvents.ts` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.ts` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.ts` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
npx tsx listInboxes.ts
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

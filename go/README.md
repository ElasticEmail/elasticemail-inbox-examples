# Elastic Email Inbox Go examples

These use the [Inbox Go SDK](https://github.com/ElasticEmail/elasticemail-inbox-go). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Go 1.23 or later. `go.mod` in this folder pins the SDK, so `go run` downloads it on first use. Each example is its own `main`, so run them one file at a time.

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.go` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.go` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.go` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.go` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.go` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.go` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.go` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.go` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.go` | none |
| [Follow the event feed](followEvents.md) | `followEvents.go` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.go` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.go` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
go run listInboxes.go
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

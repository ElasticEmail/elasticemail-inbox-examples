# Elastic Email Inbox Ruby examples

These use the [Inbox Ruby SDK](https://github.com/ElasticEmail/elasticemail-inbox-ruby). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Ruby 2.7 or later:

```bash
gem install ElasticEmailInbox
```

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.rb` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.rb` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.rb` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.rb` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.rb` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.rb` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.rb` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.rb` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.rb` | none |
| [Follow the event feed](followEvents.md) | `followEvents.rb` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.rb` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.rb` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
ruby listInboxes.rb
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

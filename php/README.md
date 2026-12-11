# Elastic Email Inbox PHP examples

These use the [Inbox PHP SDK](https://github.com/ElasticEmail/elasticemail-inbox-php). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.php` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.php` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.php` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.php` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.php` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.php` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.php` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.php` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.php` | none |
| [Follow the event feed](followEvents.md) | `followEvents.php` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.php` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.php` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
php listInboxes.php
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

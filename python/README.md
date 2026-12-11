# Elastic Email Inbox Python examples

These use the [Inbox Python SDK](https://github.com/ElasticEmail/elasticemail-inbox-python). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Python 3.11 or later. From this folder:

```bash
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt
```

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.py` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.py` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.py` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.py` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.py` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.py` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.py` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.py` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.py` | none |
| [Follow the event feed](followEvents.md) | `followEvents.py` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.py` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.py` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
python3 listInboxes.py
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

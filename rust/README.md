# Elastic Email Inbox Rust examples

These use the [Inbox Rust SDK](https://github.com/ElasticEmail/elasticemail-inbox-rust). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

Rust 1.85 or later (current versions of the dependencies use edition 2024). `Cargo.toml` in this folder lists each example as a binary, so there is nothing to set up. In your own project:

```bash
cargo add ElasticEmailInbox serde_json uuid --features uuid/v4
cargo add tokio --features macros,rt-multi-thread,time
```

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.rs` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.rs` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.rs` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.rs` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.rs` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.rs` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.rs` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.rs` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.rs` | none |
| [Follow the event feed](followEvents.md) | `followEvents.rs` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.rs` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.rs` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
cargo run --bin listInboxes
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

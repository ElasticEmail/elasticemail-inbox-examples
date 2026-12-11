# Elastic Email Inbox C# examples

These use the [Inbox C# SDK](https://github.com/ElasticEmail/elasticemail-inbox-csharp). Each example is one file you can run on its own. It reads your API key from `INBOX_API_KEY` and its other
inputs from the environment variables listed in its walkthrough.

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Examples

| Example | File | Scopes |
| --- | --- | --- |
| [List inboxes](listInboxes.md) | `listInboxes.cs` | `inboxes:read` |
| [Page through open conversations](listOpenConversations.md) | `listOpenConversations.cs` | `conversations:read` |
| [Read a conversation and download an attachment](readConversation.md) | `readConversation.cs` | `conversations:read`, `messages:read` |
| [Send an email with an idempotency key](sendEmail.md) | `sendEmail.cs` | `messages:send` |
| [Reply to a message and add an internal note](replyAndAddNote.md) | `replyAndAddNote.cs` | `messages:write` |
| [Assign and close conversations in bulk](bulkUpdateConversations.md) | `bulkUpdateConversations.cs` | `conversations:write` |
| [Search messages](searchMessages.md) | `searchMessages.cs` | `messages:read` |
| [Create a webhook endpoint](createWebhook.md) | `createWebhook.cs` | `webhooks:write` |
| [Receive webhooks and verify the signature](verifyWebhook.md) | `verifyWebhook.cs` | none |
| [Follow the event feed](followEvents.md) | `followEvents.cs` | `events:subscribe` |
| [Add and verify a custom domain](addDomain.md) | `addDomain.cs` | `domains:write` |
| [Handle errors and rate limits](handleErrors.md) | `handleErrors.cs` | `inboxes:read` |

## Run one

```bash
export INBOX_API_KEY=cdk_live_...
dotnet run listInboxes.cs
```

Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys). Give it only the scopes the examples you run need.

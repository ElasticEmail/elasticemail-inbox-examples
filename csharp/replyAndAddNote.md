# Reply to a message and add an internal note

Replies to a message in its thread, then adds a note that only your team sees.

**Needs:** `messages:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:write` scope |
| `MESSAGE_ID` | the message to reply to |
| `CONVERSATION_ID` | its conversation, for the note |

## Code

```csharp
#:package ElasticEmail.Inbox@*

using ElasticEmail.Inbox.Api;
using ElasticEmail.Inbox.Client;
using ElasticEmail.Inbox.Model;

var apiKey = Environment.GetEnvironmentVariable("INBOX_API_KEY");
if (string.IsNullOrEmpty(apiKey))
{
    Console.Error.WriteLine("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
    return 1;
}
var config = new Configuration { AccessToken = apiKey };

var messageId = Environment.GetEnvironmentVariable("MESSAGE_ID")
    ?? throw new InvalidOperationException("Set MESSAGE_ID.");
var conversationId = Environment.GetEnvironmentVariable("CONVERSATION_ID")
    ?? throw new InvalidOperationException("Set CONVERSATION_ID.");

var messages = new MessagesApi(config);

var reply = await messages.ReplyToMessageAsync(
    messageId,
    replyToMessageRequest: new ReplyToMessageRequest(
        text: "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days."));
Console.WriteLine($"Replied: {reply.Data.Id}");

var note = await messages.AddNoteAsync(
    conversationId,
    addNoteRequest: new AddNoteRequest(text: "Refund issued in Stripe, ticket can close."));
Console.WriteLine($"Note added: {note.Data.Id}");
return 0;
```

## Run

```bash
export INBOX_API_KEY=...
export MESSAGE_ID=...
export CONVERSATION_ID=...
dotnet run replyAndAddNote.cs
```

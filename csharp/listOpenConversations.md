# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` scope |
| `INBOX_ID` | the inbox to read |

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

var inboxId = Environment.GetEnvironmentVariable("INBOX_ID")
    ?? throw new InvalidOperationException("Set INBOX_ID.");

var conversations = new ConversationsApi(config);
string? cursor = null;
while (true)
{
    var page = await conversations.ListConversationsAsync(inboxId: inboxId, status: "open", limit: 50, cursor: cursor);
    foreach (var conversation in page.Data)
    {
        var count = conversation.MessageCount;
        Console.WriteLine($"{conversation.Id}  {conversation.Subject ?? "(no subject)"}  {count} message{(count == 1 ? "" : "s")}");
    }
    if (!page.HasMore)
    {
        break;
    }
    cursor = page.NextCursor;
}
return 0;
```

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
dotnet run listOpenConversations.cs
```

# Follow the event feed

Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL.

**Needs:** `events:subscribe` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `events:subscribe` scope |
| `CONSUMER` | a name for this reader's checkpoint |

## Code

```csharp
#:package ElasticEmail.Inbox@*

using ElasticEmail.Inbox.Api;
using ElasticEmail.Inbox.Client;
using ElasticEmail.Inbox.Model;
using Newtonsoft.Json.Linq;

var apiKey = Environment.GetEnvironmentVariable("INBOX_API_KEY");
if (string.IsNullOrEmpty(apiKey))
{
    Console.Error.WriteLine("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
    return 1;
}
var config = new Configuration { AccessToken = apiKey };

var consumer = Environment.GetEnvironmentVariable("CONSUMER") ?? "example-reader";

var events = new EventsApi(config);

string? after;
try
{
    after = (await events.GetEventCheckpointAsync(consumer)).Data.Cursor;
}
catch (ApiException e) when (e.ErrorCode == 404)
{
    after = null; // first run: start at the oldest event still kept (30 days)
}

while (true)
{
    // Holds up to 30 seconds when there is nothing new.
    var page = await events.ListEventsAsync(after: after, limit: 100, wait: 30);
    foreach (var ev in page.Data)
    {
        // ev.ActualInstance is a MessageReceivedEvent, ConversationAssignedEvent and so on.
        var item = JObject.Parse(ev.ToJson());
        Console.WriteLine($"{item["created_at"]}  {item["type"]}  {item["id"]}");
    }
    if (!string.IsNullOrEmpty(page.NextCursor))
    {
        after = page.NextCursor;
        await events.PutEventCheckpointAsync(consumer, new PutEventCheckpointRequest(cursor: after));
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONSUMER=...
dotnet run followEvents.cs
```

# Search messages

Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids.

**Needs:** `messages:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:read` scope |
| `QUERY` | what to search for |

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

var query = Environment.GetEnvironmentVariable("QUERY")
    ?? throw new InvalidOperationException("Set QUERY.");

var search = new SearchApi(config);
var results = await search.SearchMessagesAsync(new SearchMessagesRequest(query: query, limit: 20));
foreach (var hit in results.Data)
{
    Console.WriteLine($"{hit.CreatedAt:u}  {hit.Subject ?? "(no subject)"}  conversation {hit.ConversationId}");
}
return 0;
```

## Run

```bash
export INBOX_API_KEY=...
export QUERY=...
dotnet run searchMessages.cs
```

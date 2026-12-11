# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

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

var conversationIds = (Environment.GetEnvironmentVariable("CONVERSATION_IDS") ?? "")
    .Split(',')
    .Select(id => id.Trim())
    .Where(id => id.Length > 0)
    .ToList();
var assigneeId = Environment.GetEnvironmentVariable("ASSIGNEE_ID")
    ?? throw new InvalidOperationException("Set ASSIGNEE_ID.");

var conversations = new ConversationsApi(config);
var result = await conversations.BatchUpdateConversationsAsync(
    new BatchUpdateConversationsRequest(
        conversationIds: conversationIds,
        assigneeId: assigneeId,
        status: BatchUpdateConversationsRequest.StatusEnum.Closed));
Console.WriteLine($"Updated {result.Data.Succeeded} of {conversationIds.Count}");
foreach (var failure in result.Data.Failed)
{
    Console.WriteLine($"  {failure.ConversationId}: {failure.Code}");
}
return 0;
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
dotnet run bulkUpdateConversations.cs
```

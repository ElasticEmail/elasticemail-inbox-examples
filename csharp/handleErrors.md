# Handle errors and rate limits

Reads the problem body of a failed call: its stable `code`, the `remedies` and the `request_id`. On `rate_limited` it waits for `Retry-After` and tries once more.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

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

var inboxes = new InboxesApi(config);
try
{
    ListInboxesResponse result;
    try
    {
        result = await inboxes.ListInboxesAsync(limit: 10);
    }
    catch (ApiException e) when (e.ErrorCode == 429)
    {
        await Task.Delay(TimeSpan.FromSeconds(RetryAfterSeconds(e)));
        result = await inboxes.ListInboxesAsync(limit: 10);
    }
    Console.WriteLine($"{result.Data.Count} inboxes");
}
catch (ApiException e)
{
    var problem = ParseProblem(e.ErrorContent as string);
    Console.WriteLine($"{e.ErrorCode} {problem["code"]}: {problem["detail"]}");
    foreach (var remedy in problem["remedies"] ?? new JArray())
    {
        Console.WriteLine($"  - {remedy["summary"]}");
    }
    Console.WriteLine($"request_id: {problem["request_id"]} (quote it to support)");
    return 1;
}
return 0;

static int RetryAfterSeconds(ApiException e)
{
    // Header names are kept as the server sent them, so compare without case.
    foreach (var header in e.Headers ?? new Multimap<string, string>())
    {
        if (string.Equals(header.Key, "Retry-After", StringComparison.OrdinalIgnoreCase)
            && int.TryParse(header.Value.FirstOrDefault(), out var seconds))
        {
            return seconds;
        }
    }
    return 1;
}

static JObject ParseProblem(string? body)
{
    try
    {
        return JObject.Parse(body ?? "{}");
    }
    catch (Newtonsoft.Json.JsonReaderException)
    {
        return new JObject();
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
dotnet run handleErrors.cs
```

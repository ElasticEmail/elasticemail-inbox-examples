# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with any scope (this example only uses the webhook secret) |
| `INBOX_WEBHOOK_SECRET` | the `whsec_…` secret from createWebhook |

## Code

```csharp
#:sdk Microsoft.NET.Sdk.Web
#:package ElasticEmail.Inbox@*

using System.Collections.Concurrent;
using ElasticEmail.Inbox.Client;
using Newtonsoft.Json.Linq;

var secret = Environment.GetEnvironmentVariable("INBOX_WEBHOOK_SECRET");
if (string.IsNullOrEmpty(secret))
{
    Console.Error.WriteLine("Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.");
    return 1;
}

var seenIds = new ConcurrentDictionary<string, bool>(); // use a database in production: deliveries can repeat

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.UseUrls("http://0.0.0.0:8080");
var app = builder.Build();

app.MapPost("/", async (HttpRequest request) =>
{
    using var buffer = new MemoryStream();
    await request.Body.CopyToAsync(buffer);
    var rawBody = buffer.ToArray();

    if (!Webhooks.Verify(secret, request.Headers, rawBody))
    {
        return Results.StatusCode(401);
    }

    var ev = JObject.Parse(System.Text.Encoding.UTF8.GetString(rawBody));
    if (seenIds.TryAdd((string?)ev["id"] ?? "", true))
    {
        Console.WriteLine($"{ev["type"]} for inbox {ev["inbox_id"]}");
    }
    return Results.NoContent();
});

app.Run();
return 0;
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
dotnet run verifyWebhook.cs
```

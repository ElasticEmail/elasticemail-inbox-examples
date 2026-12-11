# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `webhooks:write` scope |
| `WEBHOOK_URL` | your public https endpoint |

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

var url = Environment.GetEnvironmentVariable("WEBHOOK_URL")
    ?? throw new InvalidOperationException("Set WEBHOOK_URL.");

var webhooks = new WebhooksApi(config);
var created = await webhooks.CreateWebhookAsync(
    new CreateWebhookRequest(
        url: url,
        eventTypes: new List<CreateWebhookRequest.EventTypesEnum>
        {
            CreateWebhookRequest.EventTypesEnum.MessageReceived,
            CreateWebhookRequest.EventTypesEnum.MessageFailed,
        },
        description: "Order desk",
        enabled: true));
Console.WriteLine($"Webhook {created.Data.Id} created.");
// Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.cs.
Console.WriteLine($"Signing secret: {created.Data.Secret}");
return 0;
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
dotnet run createWebhook.cs
```

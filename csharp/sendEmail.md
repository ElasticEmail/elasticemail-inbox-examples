# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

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
var toAddress = Environment.GetEnvironmentVariable("TO_ADDRESS")
    ?? throw new InvalidOperationException("Set TO_ADDRESS.");

// One key per email. Reuse it only to retry this same send.
var idempotencyKey = Guid.NewGuid().ToString();

var messages = new MessagesApi(config);
var sent = await messages.SendEmailAsync(
    inboxId,
    new SendEmailRequest(
        to: new List<string> { toAddress },
        subject: "Your order has shipped",
        text: "Hi, your order A-1042 is on its way."),
    idempotencyKey: idempotencyKey);
Console.WriteLine($"Sent message {sent.Data.Id} in conversation {sent.Data.ConversationId} ({sent.Data.Status})");
return 0;
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
dotnet run sendEmail.cs
```

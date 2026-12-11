# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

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

var conversationId = Environment.GetEnvironmentVariable("CONVERSATION_ID")
    ?? throw new InvalidOperationException("Set CONVERSATION_ID.");

var messages = new MessagesApi(config);
var page = await messages.ListConversationMessagesAsync(conversationId, limit: 100);

Message? withAttachment = null;
foreach (var message in page.Data)
{
    Console.WriteLine($"[{message.CreatedAt:u}] {message.Direction} from {message.From}: {message.Subject}");
    var text = (message.Text ?? "").Trim();
    Console.WriteLine(text.Length > 200 ? text.Substring(0, 200) : text);
    if (withAttachment == null && message.Attachments != null && message.Attachments.Count > 0)
    {
        withAttachment = message;
    }
}

if (withAttachment != null)
{
    var download = (await messages.GetMessageAttachmentAsync(withAttachment.Id, withAttachment.Attachments[0].Id)).Data;
    Console.WriteLine($"Download {download.Filename} before {download.ExpiresAt:u}: {download.DownloadUrl}");
}
return 0;
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_ID=...
dotnet run readConversation.cs
```

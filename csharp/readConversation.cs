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

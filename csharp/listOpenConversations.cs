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

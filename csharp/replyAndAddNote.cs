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

var messageId = Environment.GetEnvironmentVariable("MESSAGE_ID")
    ?? throw new InvalidOperationException("Set MESSAGE_ID.");
var conversationId = Environment.GetEnvironmentVariable("CONVERSATION_ID")
    ?? throw new InvalidOperationException("Set CONVERSATION_ID.");

var messages = new MessagesApi(config);

var reply = await messages.ReplyToMessageAsync(
    messageId,
    replyToMessageRequest: new ReplyToMessageRequest(
        text: "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days."));
Console.WriteLine($"Replied: {reply.Data.Id}");

var note = await messages.AddNoteAsync(
    conversationId,
    addNoteRequest: new AddNoteRequest(text: "Refund issued in Stripe, ticket can close."));
Console.WriteLine($"Note added: {note.Data.Id}");
return 0;

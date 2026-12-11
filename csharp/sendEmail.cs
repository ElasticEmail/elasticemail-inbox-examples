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

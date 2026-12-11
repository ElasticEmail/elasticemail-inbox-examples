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

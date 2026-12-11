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

var inboxes = await new InboxesApi(config).ListInboxesAsync(limit: 100);
foreach (var inbox in inboxes.Data)
{
    Console.WriteLine($"{inbox.Id}  {inbox.EmailAddress}  ({inbox.DisplayName ?? "no name"})");
}
return 0;

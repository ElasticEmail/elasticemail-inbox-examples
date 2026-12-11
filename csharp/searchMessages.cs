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

var query = Environment.GetEnvironmentVariable("QUERY")
    ?? throw new InvalidOperationException("Set QUERY.");

var search = new SearchApi(config);
var results = await search.SearchMessagesAsync(new SearchMessagesRequest(query: query, limit: 20));
foreach (var hit in results.Data)
{
    Console.WriteLine($"{hit.CreatedAt:u}  {hit.Subject ?? "(no subject)"}  conversation {hit.ConversationId}");
}
return 0;

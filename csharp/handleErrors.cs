#:package ElasticEmail.Inbox@*

using ElasticEmail.Inbox.Api;
using ElasticEmail.Inbox.Client;
using ElasticEmail.Inbox.Model;
using Newtonsoft.Json.Linq;

var apiKey = Environment.GetEnvironmentVariable("INBOX_API_KEY");
if (string.IsNullOrEmpty(apiKey))
{
    Console.Error.WriteLine("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
    return 1;
}
var config = new Configuration { AccessToken = apiKey };

var inboxes = new InboxesApi(config);
try
{
    ListInboxesResponse result;
    try
    {
        result = await inboxes.ListInboxesAsync(limit: 10);
    }
    catch (ApiException e) when (e.ErrorCode == 429)
    {
        await Task.Delay(TimeSpan.FromSeconds(RetryAfterSeconds(e)));
        result = await inboxes.ListInboxesAsync(limit: 10);
    }
    Console.WriteLine($"{result.Data.Count} inboxes");
}
catch (ApiException e)
{
    var problem = ParseProblem(e.ErrorContent as string);
    Console.WriteLine($"{e.ErrorCode} {problem["code"]}: {problem["detail"]}");
    foreach (var remedy in problem["remedies"] ?? new JArray())
    {
        Console.WriteLine($"  - {remedy["summary"]}");
    }
    Console.WriteLine($"request_id: {problem["request_id"]} (quote it to support)");
    return 1;
}
return 0;

static int RetryAfterSeconds(ApiException e)
{
    // Header names are kept as the server sent them, so compare without case.
    foreach (var header in e.Headers ?? new Multimap<string, string>())
    {
        if (string.Equals(header.Key, "Retry-After", StringComparison.OrdinalIgnoreCase)
            && int.TryParse(header.Value.FirstOrDefault(), out var seconds))
        {
            return seconds;
        }
    }
    return 1;
}

static JObject ParseProblem(string? body)
{
    try
    {
        return JObject.Parse(body ?? "{}");
    }
    catch (Newtonsoft.Json.JsonReaderException)
    {
        return new JObject();
    }
}

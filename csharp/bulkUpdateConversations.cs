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

var conversationIds = (Environment.GetEnvironmentVariable("CONVERSATION_IDS") ?? "")
    .Split(',')
    .Select(id => id.Trim())
    .Where(id => id.Length > 0)
    .ToList();
var assigneeId = Environment.GetEnvironmentVariable("ASSIGNEE_ID")
    ?? throw new InvalidOperationException("Set ASSIGNEE_ID.");

var conversations = new ConversationsApi(config);
var result = await conversations.BatchUpdateConversationsAsync(
    new BatchUpdateConversationsRequest(
        conversationIds: conversationIds,
        assigneeId: assigneeId,
        status: BatchUpdateConversationsRequest.StatusEnum.Closed));
Console.WriteLine($"Updated {result.Data.Succeeded} of {conversationIds.Count}");
foreach (var failure in result.Data.Failed)
{
    Console.WriteLine($"  {failure.ConversationId}: {failure.Code}");
}
return 0;

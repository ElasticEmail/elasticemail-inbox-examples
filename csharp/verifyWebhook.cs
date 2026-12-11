#:sdk Microsoft.NET.Sdk.Web
#:package ElasticEmail.Inbox@*

using System.Collections.Concurrent;
using ElasticEmail.Inbox.Client;
using Newtonsoft.Json.Linq;

var secret = Environment.GetEnvironmentVariable("INBOX_WEBHOOK_SECRET");
if (string.IsNullOrEmpty(secret))
{
    Console.Error.WriteLine("Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.");
    return 1;
}

var seenIds = new ConcurrentDictionary<string, bool>(); // use a database in production: deliveries can repeat

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.UseUrls("http://0.0.0.0:8080");
var app = builder.Build();

app.MapPost("/", async (HttpRequest request) =>
{
    using var buffer = new MemoryStream();
    await request.Body.CopyToAsync(buffer);
    var rawBody = buffer.ToArray();

    if (!Webhooks.Verify(secret, request.Headers, rawBody))
    {
        return Results.StatusCode(401);
    }

    var ev = JObject.Parse(System.Text.Encoding.UTF8.GetString(rawBody));
    if (seenIds.TryAdd((string?)ev["id"] ?? "", true))
    {
        Console.WriteLine($"{ev["type"]} for inbox {ev["inbox_id"]}");
    }
    return Results.NoContent();
});

app.Run();
return 0;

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

var name = Environment.GetEnvironmentVariable("DOMAIN")
    ?? throw new InvalidOperationException("Set DOMAIN.");

var domains = new DomainsApi(config);
var domain = (await domains.CreateDomainAsync(new CreateDomainRequest(name: name))).Data;

Console.WriteLine($"Create these DNS records for {domain.Name}:");
foreach (var record in domain.DnsRecords)
{
    Console.WriteLine($"  {record.Type,-5} {record.Name}  {record.Value}");
}

var checkedDomain = (await domains.VerifyDomainAsync(domain.Id)).Data;
Console.WriteLine($"Status: {checkedDomain.Status}");
foreach (var record in checkedDomain.DnsRecords)
{
    Console.WriteLine($"  {(record.Verified ? "ok     " : "missing")} {record.Purpose}");
}
return 0;

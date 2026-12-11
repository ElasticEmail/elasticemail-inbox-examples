# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

The [.NET SDK](https://dotnet.microsoft.com/download) 10 or later. Each example is a [file-based app](https://learn.microsoft.com/dotnet/core/sdk/file-based-apps): its first line, `#:package ElasticEmail.Inbox@*`, makes `dotnet run` download the latest [`ElasticEmail.Inbox`](https://www.nuget.org/packages/ElasticEmail.Inbox) from NuGet, so there is no project file to create.

In your own project, add the package instead:

```bash
dotnet add package ElasticEmail.Inbox
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```csharp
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
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
dotnet run addDomain.cs
```

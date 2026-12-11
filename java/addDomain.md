# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Java 11 or later and Maven. The Inbox Java SDK isn't on Maven Central yet, so build it from its repository and put its classpath in `CLASSPATH`, which `java` reads. From this folder:

```bash
git clone https://github.com/ElasticEmail/elasticemail-inbox-java.git
(cd elasticemail-inbox-java && mvn -q -DskipTests package)
export CLASSPATH="$PWD/elasticemail-inbox-java/target/classes:$PWD/elasticemail-inbox-java/target/lib/*"
```

`mvn package` compiles the SDK and copies its dependencies (OkHttp, Gson) to `target/lib/`. On Windows, separate classpath entries with `;`.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```java
import com.elasticemail.inbox.api.DomainsApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.CreateDomainRequest;
import com.elasticemail.inbox.model.Domain;
import com.elasticemail.inbox.model.DomainDnsRecord;

public class addDomain {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        String name = System.getenv("DOMAIN");

        DomainsApi domains = new DomainsApi(client);
        Domain domain = domains.createDomain(new CreateDomainRequest().name(name), null).getData();

        System.out.println("Create these DNS records for " + domain.getName() + ":");
        for (DomainDnsRecord record : domain.getDnsRecords()) {
            System.out.println(String.format("  %-5s %s  %s", record.getType(), record.getName(), record.getValue()));
        }

        Domain checked = domains.verifyDomain(domain.getId(), null, null).getData();
        System.out.println("Status: " + checked.getStatus());
        for (DomainDnsRecord record : checked.getDnsRecords()) {
            System.out.println("  " + (Boolean.TRUE.equals(record.getVerified()) ? "ok     " : "missing") + " " + record.getPurpose());
        }
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
java addDomain.java
```

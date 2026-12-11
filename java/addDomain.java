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

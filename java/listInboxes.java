import com.elasticemail.inbox.api.InboxesApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.Inbox;
import com.elasticemail.inbox.model.ListInboxesResponse;

public class listInboxes {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        ListInboxesResponse inboxes = new InboxesApi(client).listInboxes(null, 100, null);
        for (Inbox inbox : inboxes.getData()) {
            String name = inbox.getDisplayName() != null ? inbox.getDisplayName() : "no name";
            System.out.println(inbox.getId() + "  " + inbox.getEmailAddress() + "  (" + name + ")");
        }
    }
}

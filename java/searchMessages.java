import com.elasticemail.inbox.api.SearchApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.SearchHit;
import com.elasticemail.inbox.model.SearchMessagesRequest;
import com.elasticemail.inbox.model.SearchMessagesResponse;

public class searchMessages {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        String query = System.getenv("QUERY");

        SearchApi search = new SearchApi(client);
        SearchMessagesResponse results = search.searchMessages(new SearchMessagesRequest().query(query).limit(20));
        for (SearchHit hit : results.getData()) {
            String subject = hit.getSubject() != null ? hit.getSubject() : "(no subject)";
            System.out.println(hit.getCreatedAt() + "  " + subject + "  conversation " + hit.getConversationId());
        }
    }
}

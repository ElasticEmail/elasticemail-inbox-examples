import com.elasticemail.inbox.api.ConversationsApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.Conversation;
import com.elasticemail.inbox.model.ListConversationsResponse;

public class listOpenConversations {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        String inboxId = System.getenv("INBOX_ID");

        ConversationsApi conversations = new ConversationsApi(client);
        String cursor = null;
        while (true) {
            ListConversationsResponse page = conversations.listConversations(
                    inboxId, "open", null, null, null, null, null, null, null, null, null, null, 50, cursor);
            for (Conversation conversation : page.getData()) {
                String subject = conversation.getSubject() != null ? conversation.getSubject() : "(no subject)";
                int count = conversation.getMessageCount();
                System.out.println(conversation.getId() + "  " + subject + "  " + count + " message" + (count == 1 ? "" : "s"));
            }
            if (!page.getHasMore()) {
                break;
            }
            cursor = page.getNextCursor();
        }
    }
}

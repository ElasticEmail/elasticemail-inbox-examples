import com.elasticemail.inbox.api.ConversationsApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.BatchUpdateConversationsRequest;
import com.elasticemail.inbox.model.BatchUpdateConversationsResponse;
import com.elasticemail.inbox.model.ConversationBatchResultFailedInner;
import java.util.ArrayList;
import java.util.List;

public class bulkUpdateConversations {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        List<String> conversationIds = new ArrayList<>();
        String idsVariable = System.getenv("CONVERSATION_IDS");
        for (String id : (idsVariable != null ? idsVariable : "").split(",")) {
            if (!id.trim().isEmpty()) {
                conversationIds.add(id.trim());
            }
        }
        String assigneeId = System.getenv("ASSIGNEE_ID");

        ConversationsApi conversations = new ConversationsApi(client);
        BatchUpdateConversationsResponse result = conversations.batchUpdateConversations(
                new BatchUpdateConversationsRequest()
                        .conversationIds(conversationIds)
                        .assigneeId(assigneeId)
                        .status(BatchUpdateConversationsRequest.StatusEnum.CLOSED),
                null);
        System.out.println("Updated " + result.getData().getSucceeded() + " of " + conversationIds.size());
        for (ConversationBatchResultFailedInner failure : result.getData().getFailed()) {
            System.out.println("  " + failure.getConversationId() + ": " + failure.getCode());
        }
    }
}

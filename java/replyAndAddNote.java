import com.elasticemail.inbox.api.MessagesApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.AddNoteRequest;
import com.elasticemail.inbox.model.AddNoteResponse;
import com.elasticemail.inbox.model.ReplyToMessageRequest;
import com.elasticemail.inbox.model.ReplyToMessageResponse;

public class replyAndAddNote {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        String messageId = System.getenv("MESSAGE_ID");
        String conversationId = System.getenv("CONVERSATION_ID");

        MessagesApi messages = new MessagesApi(client);

        ReplyToMessageResponse reply = messages.replyToMessage(messageId, null, new ReplyToMessageRequest()
                .text("Thanks, we've refunded the order. It shows on your statement in 3 to 5 days."));
        System.out.println("Replied: " + reply.getData().getId());

        AddNoteResponse note = messages.addNote(conversationId, null, new AddNoteRequest()
                .text("Refund issued in Stripe, ticket can close."));
        System.out.println("Note added: " + note.getData().getId());
    }
}

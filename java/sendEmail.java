import com.elasticemail.inbox.api.MessagesApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.SendEmailRequest;
import com.elasticemail.inbox.model.SendEmailResponse;
import java.util.Collections;
import java.util.UUID;

public class sendEmail {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        String inboxId = System.getenv("INBOX_ID");
        String toAddress = System.getenv("TO_ADDRESS");

        // One key per email. Reuse it only to retry this same send.
        String idempotencyKey = UUID.randomUUID().toString();

        MessagesApi messages = new MessagesApi(client);
        SendEmailResponse sent = messages.sendEmail(
                inboxId,
                new SendEmailRequest()
                        .to(Collections.singletonList(toAddress))
                        .subject("Your order has shipped")
                        .text("Hi, your order A-1042 is on its way."),
                idempotencyKey);
        System.out.println("Sent message " + sent.getData().getId() + " in conversation "
                + sent.getData().getConversationId() + " (" + sent.getData().getStatus() + ")");
    }
}

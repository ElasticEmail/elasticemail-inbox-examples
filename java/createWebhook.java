import com.elasticemail.inbox.api.WebhooksApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.CreateWebhookRequest;
import com.elasticemail.inbox.model.CreateWebhookResponse;
import java.net.URI;
import java.util.Arrays;

public class createWebhook {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        String url = System.getenv("WEBHOOK_URL");

        WebhooksApi webhooks = new WebhooksApi(client);
        CreateWebhookResponse created = webhooks.createWebhook(
                new CreateWebhookRequest()
                        .url(URI.create(url))
                        .eventTypes(Arrays.asList(
                                CreateWebhookRequest.EventTypesEnum.MESSAGE_RECEIVED,
                                CreateWebhookRequest.EventTypesEnum.MESSAGE_FAILED))
                        .description("Order desk"),
                null);
        System.out.println("Webhook " + created.getData().getId() + " created.");
        // Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.java.
        System.out.println("Signing secret: " + created.getData().getSecret());
    }
}

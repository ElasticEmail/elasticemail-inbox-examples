# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `webhooks:write` scope |
| `WEBHOOK_URL` | your public https endpoint |

## Code

```java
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
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
java createWebhook.java
```

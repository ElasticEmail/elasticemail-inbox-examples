# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

## Code

```java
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
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
java sendEmail.java
```

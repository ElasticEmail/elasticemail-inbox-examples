# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `conversations:read` scope |
| `INBOX_ID` | the inbox to read |

## Code

```java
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
```

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
java listOpenConversations.java
```

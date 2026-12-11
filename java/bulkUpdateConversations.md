# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

## Code

```java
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
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
java bulkUpdateConversations.java
```

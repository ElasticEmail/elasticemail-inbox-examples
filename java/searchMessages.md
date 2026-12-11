# Search messages

Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids.

**Needs:** `messages:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `messages:read` scope |
| `QUERY` | what to search for |

## Code

```java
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
```

## Run

```bash
export INBOX_API_KEY=...
export QUERY=...
java searchMessages.java
```

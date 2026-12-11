# Handle errors and rate limits

Reads the problem body of a failed call: its stable `code`, the `remedies` and the `request_id`. On `rate_limited` it waits for `Retry-After` and tries once more.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

## Code

```java
import com.elasticemail.inbox.api.InboxesApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.ListInboxesResponse;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import java.util.List;

public class handleErrors {
    public static void main(String[] args) throws InterruptedException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        InboxesApi inboxes = new InboxesApi(client);
        try {
            ListInboxesResponse result;
            try {
                result = inboxes.listInboxes(null, 10, null);
            } catch (ApiException e) {
                if (e.getCode() != 429) {
                    throw e;
                }
                Thread.sleep(retryAfterSeconds(e) * 1000L);
                result = inboxes.listInboxes(null, 10, null);
            }
            System.out.println(result.getData().size() + " inboxes");
        } catch (ApiException e) {
            JsonObject problem = parseProblem(e.getResponseBody());
            System.out.println(e.getCode() + " " + text(problem, "code") + ": " + text(problem, "detail"));
            if (problem.has("remedies") && problem.get("remedies").isJsonArray()) {
                for (JsonElement remedy : problem.getAsJsonArray("remedies")) {
                    System.out.println("  - " + text(remedy.getAsJsonObject(), "summary"));
                }
            }
            System.out.println("request_id: " + text(problem, "request_id") + " (quote it to support)");
            System.exit(1);
        }
    }

    // OkHttp gives header names in lower case.
    static int retryAfterSeconds(ApiException e) {
        List<String> values = e.getResponseHeaders() != null ? e.getResponseHeaders().get("retry-after") : null;
        try {
            return values != null && !values.isEmpty() ? Integer.parseInt(values.get(0).trim()) : 1;
        } catch (NumberFormatException ignored) {
            return 1;
        }
    }

    static JsonObject parseProblem(String body) {
        try {
            JsonElement parsed = JsonParser.parseString(body == null ? "{}" : body);
            return parsed.isJsonObject() ? parsed.getAsJsonObject() : new JsonObject();
        } catch (RuntimeException ignored) {
            return new JsonObject();
        }
    }

    static String text(JsonObject object, String name) {
        JsonElement value = object.get(name);
        return value == null || value.isJsonNull() ? null : value.getAsString();
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
java handleErrors.java
```

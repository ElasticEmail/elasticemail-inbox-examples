# Follow the event feed

Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL.

**Needs:** `events:subscribe` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `events:subscribe` scope |
| `CONSUMER` | a name for this reader's checkpoint |

## Code

```java
import com.elasticemail.inbox.api.EventsApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.Event;
import com.elasticemail.inbox.model.ListEventsResponse;
import com.elasticemail.inbox.model.PutEventCheckpointRequest;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

public class followEvents {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);
        // A long poll holds the request for up to 30 seconds; OkHttp's default read timeout is 10.
        client.setReadTimeout(40_000);

        String consumer = System.getenv("CONSUMER") != null ? System.getenv("CONSUMER") : "example-reader";

        EventsApi events = new EventsApi(client);

        String after;
        try {
            after = events.getEventCheckpoint(consumer).getData().getCursor();
        } catch (ApiException e) {
            if (e.getCode() != 404) {
                throw e;
            }
            after = null; // first run: start at the oldest event still kept (30 days)
        }

        while (true) {
            // Holds up to 30 seconds when there is nothing new.
            ListEventsResponse page = events.listEvents(after, null, null, null, 100, 30);
            for (Event event : page.getData()) {
                // event.getActualInstance() is a MessageReceivedEvent, ConversationAssignedEvent and so on.
                JsonObject item = JsonParser.parseString(event.toJson()).getAsJsonObject();
                System.out.println(item.get("created_at").getAsString() + "  " + item.get("type").getAsString()
                        + "  " + item.get("id").getAsString());
            }
            if (page.getNextCursor() != null) {
                after = page.getNextCursor();
                events.putEventCheckpoint(consumer, new PutEventCheckpointRequest().cursor(after));
            }
        }
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONSUMER=...
java followEvents.java
```

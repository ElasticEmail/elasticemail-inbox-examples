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

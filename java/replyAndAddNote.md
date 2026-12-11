# Reply to a message and add an internal note

Replies to a message in its thread, then adds a note that only your team sees.

**Needs:** `messages:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `messages:write` scope |
| `MESSAGE_ID` | the message to reply to |
| `CONVERSATION_ID` | its conversation, for the note |

## Code

```java
import com.elasticemail.inbox.api.MessagesApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.AddNoteRequest;
import com.elasticemail.inbox.model.AddNoteResponse;
import com.elasticemail.inbox.model.ReplyToMessageRequest;
import com.elasticemail.inbox.model.ReplyToMessageResponse;

public class replyAndAddNote {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        String messageId = System.getenv("MESSAGE_ID");
        String conversationId = System.getenv("CONVERSATION_ID");

        MessagesApi messages = new MessagesApi(client);

        ReplyToMessageResponse reply = messages.replyToMessage(messageId, null, new ReplyToMessageRequest()
                .text("Thanks, we've refunded the order. It shows on your statement in 3 to 5 days."));
        System.out.println("Replied: " + reply.getData().getId());

        AddNoteResponse note = messages.addNote(conversationId, null, new AddNoteRequest()
                .text("Refund issued in Stripe, ticket can close."));
        System.out.println("Note added: " + note.getData().getId());
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export MESSAGE_ID=...
export CONVERSATION_ID=...
java replyAndAddNote.java
```

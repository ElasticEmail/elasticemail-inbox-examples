# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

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
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

## Code

```java
import com.elasticemail.inbox.api.MessagesApi;
import com.elasticemail.inbox.client.ApiClient;
import com.elasticemail.inbox.client.ApiException;
import com.elasticemail.inbox.client.Configuration;
import com.elasticemail.inbox.model.AttachmentDownload;
import com.elasticemail.inbox.model.ListConversationMessagesResponse;
import com.elasticemail.inbox.model.Message;

public class readConversation {
    public static void main(String[] args) throws ApiException {
        String apiKey = System.getenv("INBOX_API_KEY");
        if (apiKey == null || apiKey.isEmpty()) {
            System.err.println("Set INBOX_API_KEY to an Elastic Email Inbox API key.");
            System.exit(1);
        }
        ApiClient client = Configuration.getDefaultApiClient();
        client.setBearerToken(apiKey);

        String conversationId = System.getenv("CONVERSATION_ID");

        MessagesApi messages = new MessagesApi(client);
        ListConversationMessagesResponse page = messages.listConversationMessages(conversationId, null, 100, null);

        Message withAttachment = null;
        for (Message message : page.getData()) {
            System.out.println("[" + message.getCreatedAt() + "] " + message.getDirection() + " from " + message.getFrom()
                    + ": " + message.getSubject());
            String text = message.getText() != null ? message.getText().trim() : "";
            System.out.println(text.length() > 200 ? text.substring(0, 200) : text);
            if (withAttachment == null && message.getAttachments() != null && !message.getAttachments().isEmpty()) {
                withAttachment = message;
            }
        }

        if (withAttachment != null) {
            AttachmentDownload download = messages.getMessageAttachment(
                    withAttachment.getId(), withAttachment.getAttachments().get(0).getId(), null).getData();
            System.out.println("Download " + download.getFilename() + " before " + download.getExpiresAt() + ": "
                    + download.getDownloadUrl());
        }
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_ID=...
java readConversation.java
```

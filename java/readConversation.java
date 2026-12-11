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

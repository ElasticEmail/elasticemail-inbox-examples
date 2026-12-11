import { isAxiosError } from 'axios';
import { AttachmentMeta, Configuration, MessagesApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const { INBOX_API_KEY: apiKey, CONVERSATION_ID: conversationId } = process.env;
if (!apiKey || !conversationId) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and CONVERSATION_ID to the conversation to read.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

// The generated AttachmentDownload type lists only the AttachmentMeta fields; the response also has these.
type AttachmentDownload = AttachmentMeta & { message_id: string; download_url: string; expires_at: string };

const main = async (): Promise<void> => {
    const messages = new MessagesApi(config);
    // listConversationMessages(conversationId, includeNotes, limit, cursor)
    const { data: page } = await messages.listConversationMessages(conversationId, undefined, 100);

    let first: { messageId: string; attachment: AttachmentMeta } | undefined;
    for (const message of page.data) {
        console.log(`[${message.created_at}] ${message.direction} from ${message.from}: ${message.subject}`);
        console.log((message.text ?? '').trim().slice(0, 200));
        if (message.attachments.length > 0 && !first) {
            first = { messageId: message.id, attachment: message.attachments[0] };
        }
    }

    if (first) {
        const { data } = await messages.getMessageAttachment(first.messageId, first.attachment.id);
        const download = data.data as AttachmentDownload;
        console.log(`Download ${download.filename} before ${download.expires_at}: ${download.download_url}`);
    }
};

main().catch((error: unknown) => {
    // API errors carry the HTTP status and the problem body.
    if (isAxiosError(error) && error.response) {
        console.error(error.response.status, JSON.stringify(error.response.data));
    } else {
        console.error(error);
    }
    process.exit(1);
});

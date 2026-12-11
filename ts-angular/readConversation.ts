import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { AttachmentMeta, MessagesService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function readConversation(): Promise<void> {
    const messages = inject(MessagesService);
    const conversationId = process.env['CONVERSATION_ID'];
    if (!conversationId) {
        throw new Error('Set CONVERSATION_ID to the conversation to read.');
    }

    // listConversationMessages(conversationId, includeNotes, limit, cursor)
    const page = await firstValueFrom(messages.listConversationMessages(conversationId, undefined, 100));

    let first: { messageId: string; attachment: AttachmentMeta } | undefined;
    for (const message of page.data) {
        console.log(`[${message.created_at}] ${message.direction} from ${message.from}: ${message.subject}`);
        console.log((message.text ?? '').trim().slice(0, 200));
        if (message.attachments.length > 0 && !first) {
            first = { messageId: message.id, attachment: message.attachments[0] };
        }
    }

    if (first) {
        const download = (await firstValueFrom(messages.getMessageAttachment(first.messageId, first.attachment.id))).data;
        console.log(`Download ${download.filename} before ${download.expires_at}: ${download.download_url}`);
    }
}

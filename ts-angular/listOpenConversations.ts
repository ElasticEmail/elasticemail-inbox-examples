import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { ConversationsService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function listOpenConversations(): Promise<void> {
    const conversations = inject(ConversationsService);
    const inboxId = process.env['INBOX_ID'];
    if (!inboxId) {
        throw new Error('Set INBOX_ID to the inbox to read.');
    }

    let cursor: string | undefined;
    for (;;) {
        // Arguments are positional, in the order of the API's query parameters:
        // inboxId, status, then 10 filters left out, then limit and cursor.
        const page = await firstValueFrom(conversations.listConversations(
            inboxId, 'open',
            undefined, undefined, undefined, undefined, undefined,
            undefined, undefined, undefined, undefined, undefined,
            50, cursor,
        ));
        for (const conversation of page.data) {
            const count = conversation.message_count;
            console.log(`${conversation.id}  ${conversation.subject ?? '(no subject)'}  ${count} message${count === 1 ? '' : 's'}`);
        }
        if (!page.has_more || !page.next_cursor) {
            break;
        }
        cursor = page.next_cursor;
    }
}

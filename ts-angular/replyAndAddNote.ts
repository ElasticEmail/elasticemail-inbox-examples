import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { MessagesService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function replyAndAddNote(): Promise<void> {
    const messages = inject(MessagesService);
    const messageId = process.env['MESSAGE_ID'];
    const conversationId = process.env['CONVERSATION_ID'];
    if (!messageId || !conversationId) {
        throw new Error('Set MESSAGE_ID to the message to reply to and CONVERSATION_ID to its conversation.');
    }

    // replyToMessage(messageId, idempotencyKey, body)
    const reply = await firstValueFrom(messages.replyToMessage(messageId, undefined, {
        text: "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.",
    }));
    console.log(`Replied: ${reply.data.id}`);

    // addNote(conversationId, idempotencyKey, body)
    const note = await firstValueFrom(messages.addNote(conversationId, undefined, {
        text: 'Refund issued in Stripe, ticket can close.',
    }));
    console.log(`Note added: ${note.data.id}`);
}

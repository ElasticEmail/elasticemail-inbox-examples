import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { MessagesService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function sendEmail(): Promise<void> {
    const messages = inject(MessagesService);
    const inboxId = process.env['INBOX_ID'];
    const toAddress = process.env['TO_ADDRESS'];
    if (!inboxId || !toAddress) {
        throw new Error('Set INBOX_ID to the inbox to send from and TO_ADDRESS to the recipient.');
    }

    // One key per email. Reuse it only to retry this same send.
    const idempotencyKey = crypto.randomUUID();

    const sent = await firstValueFrom(messages.sendEmail(
        inboxId,
        {
            to: [toAddress],
            subject: 'Your order has shipped',
            text: 'Hi, your order A-1042 is on its way.',
        },
        idempotencyKey,
    ));
    console.log(`Sent message ${sent.data.id} in conversation ${sent.data.conversation_id} (${sent.data.status})`);
}

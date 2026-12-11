import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { WebhooksService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function createWebhook(): Promise<void> {
    const webhooks = inject(WebhooksService);
    const url = process.env['WEBHOOK_URL'];
    if (!url) {
        throw new Error('Set WEBHOOK_URL to your public https endpoint.');
    }

    const created = await firstValueFrom(webhooks.createWebhook({
        url,
        event_types: ['message.received', 'message.failed'],
        description: 'Order desk',
    }));
    console.log(`Webhook ${created.data.id} created.`);
    // Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.ts.
    console.log(`Signing secret: ${created.data.secret}`);
}

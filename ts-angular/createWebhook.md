# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `webhooks:write` scope |
| `WEBHOOK_URL` | your public https endpoint |

## Code

```typescript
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
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
npx tsx run.ts createWebhook.ts
```

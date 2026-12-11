# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

## Code

```typescript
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
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
npx tsx run.ts sendEmail.ts
```

# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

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
import { randomUUID } from 'crypto';
import { isAxiosError } from 'axios';
import { Configuration, MessagesApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const { INBOX_API_KEY: apiKey, INBOX_ID: inboxId, TO_ADDRESS: toAddress } = process.env;
if (!apiKey || !inboxId || !toAddress) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key, INBOX_ID to the inbox to send from and TO_ADDRESS to the recipient.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

// One key per email. Reuse it only to retry this same send.
const idempotencyKey = randomUUID();

const main = async (): Promise<void> => {
    const messages = new MessagesApi(config);
    const { data: sent } = await messages.sendEmail(
        inboxId,
        {
            to: [toAddress],
            subject: 'Your order has shipped',
            text: 'Hi, your order A-1042 is on its way.',
        },
        idempotencyKey,
    );
    console.log(`Sent message ${sent.data.id} in conversation ${sent.data.conversation_id} (${sent.data.status})`);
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
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
npx tsx sendEmail.ts
```

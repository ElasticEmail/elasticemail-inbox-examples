# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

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
import { isAxiosError } from 'axios';
import { Configuration, WebhooksApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const { INBOX_API_KEY: apiKey, WEBHOOK_URL: url } = process.env;
if (!apiKey || !url) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and WEBHOOK_URL to your public https endpoint.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

const main = async (): Promise<void> => {
    const { data: created } = await new WebhooksApi(config).createWebhook({
        url: url,
        event_types: ['message.received', 'message.failed'],
        description: 'Order desk',
    });
    console.log(`Webhook ${created.data.id} created.`);
    // Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.ts.
    // The generated WebhookWithSecret type leaves out `secret`; the response has it.
    const { secret } = created.data as typeof created.data & { secret: string | null };
    console.log(`Signing secret: ${secret}`);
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

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
npx tsx createWebhook.ts
```

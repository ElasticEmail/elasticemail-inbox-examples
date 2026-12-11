# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with any scope (this example only uses the webhook secret) |
| `INBOX_WEBHOOK_SECRET` | the `whsec_…` secret from createWebhook |

## Code

```typescript
import { createServer } from 'http';
import { verifyWebhook } from '@elasticemail/elasticemail-inbox-client-ts-axios/dist/webhooks';

const secret = process.env.INBOX_WEBHOOK_SECRET;
if (!secret) {
    console.error('Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.');
    process.exit(1);
}

const seenIds = new Set<string>(); // use a database in production: deliveries can repeat

const server = createServer((req, res) => {
    if (req.method !== 'POST') {
        res.writeHead(405).end();
        return;
    }
    const chunks: Buffer[] = [];
    req.on('data', (chunk: Buffer) => chunks.push(chunk));
    req.on('end', () => {
        const rawBody = Buffer.concat(chunks);
        if (!verifyWebhook(secret, req.headers, rawBody)) {
            res.writeHead(401).end();
            return;
        }

        const event = JSON.parse(rawBody.toString('utf8')) as { id: string; type: string; inbox_id: string | null };
        if (!seenIds.has(event.id)) {
            seenIds.add(event.id);
            console.log(`${event.type} for inbox ${event.inbox_id}`);
        }

        res.writeHead(204).end();
    });
});

server.listen(8080);
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
npx tsx verifyWebhook.ts
```

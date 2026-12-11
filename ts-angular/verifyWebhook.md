# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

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
// webhooks.ts is in the root of the SDK repository, not in the npm package. Copy it into your server code.
import * as webhooks from '../../webhooks';

export async function verifyWebhook(): Promise<void> {
    const secret = process.env['INBOX_WEBHOOK_SECRET'];
    if (!secret) {
        throw new Error('Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.');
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
            if (!webhooks.verifyWebhook(secret, req.headers, rawBody)) {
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
}
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
npx tsx run.ts verifyWebhook.ts
```

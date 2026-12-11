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

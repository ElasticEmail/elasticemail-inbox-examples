const http = require('http');
const { verifyWebhook } = require('@elasticemail/elasticemail-inbox-client/dist/Webhooks');

const secret = process.env.INBOX_WEBHOOK_SECRET;
if (!secret) {
    console.error('Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.');
    process.exit(1);
}

const seenIds = new Set(); // use a database in production: deliveries can repeat

const server = http.createServer((req, res) => {
    if (req.method !== 'POST') {
        res.writeHead(405).end();
        return;
    }
    const chunks = [];
    req.on('data', (chunk) => chunks.push(chunk));
    req.on('end', () => {
        const rawBody = Buffer.concat(chunks);
        if (!verifyWebhook(secret, req.headers, rawBody)) {
            res.writeHead(401).end();
            return;
        }

        const event = JSON.parse(rawBody.toString('utf8'));
        if (!seenIds.has(event.id)) {
            seenIds.add(event.id);
            console.log(`${event.type} for inbox ${event.inbox_id}`);
        }

        res.writeHead(204).end();
    });
});

server.listen(8080);

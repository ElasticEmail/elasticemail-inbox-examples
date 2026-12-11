const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const { INBOX_API_KEY: apiKey, WEBHOOK_URL: url } = process.env;
if (!apiKey || !url) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and WEBHOOK_URL to your public https endpoint.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

async function main() {
    const created = await new ElasticEmailInbox.WebhooksApi().createWebhook({
        url,
        event_types: ['message.received', 'message.failed'],
        description: 'Order desk',
    });
    console.log(`Webhook ${created.data.id} created.`);
    // Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.js.
    console.log(`Signing secret: ${created.data.secret}`);
}

main().catch((error) => {
    // API errors carry the HTTP status and the problem body.
    console.error(error.status ? `${error.status} ${JSON.stringify(error.body)}` : error);
    process.exit(1);
});

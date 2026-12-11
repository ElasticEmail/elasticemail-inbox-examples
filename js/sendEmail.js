const crypto = require('crypto');
const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const { INBOX_API_KEY: apiKey, INBOX_ID: inboxId, TO_ADDRESS: toAddress } = process.env;
if (!apiKey || !inboxId || !toAddress) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key, INBOX_ID to the inbox to send from and TO_ADDRESS to the recipient.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

// One key per email. Reuse it only to retry this same send.
const idempotencyKey = crypto.randomUUID();

async function main() {
    const messages = new ElasticEmailInbox.MessagesApi();
    const sent = await messages.sendEmail(
        inboxId,
        {
            to: [toAddress],
            subject: 'Your order has shipped',
            text: 'Hi, your order A-1042 is on its way.',
        },
        { idempotencyKey },
    );
    console.log(`Sent message ${sent.data.id} in conversation ${sent.data.conversation_id} (${sent.data.status})`);
}

main().catch((error) => {
    // API errors carry the HTTP status and the problem body.
    console.error(error.status ? `${error.status} ${JSON.stringify(error.body)}` : error);
    process.exit(1);
});

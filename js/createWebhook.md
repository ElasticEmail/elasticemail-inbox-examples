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

```javascript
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
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
node createWebhook.js
```

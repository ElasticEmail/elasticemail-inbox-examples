# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

## Code

```javascript
const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const { INBOX_API_KEY: apiKey, CONVERSATION_ID: conversationId } = process.env;
if (!apiKey || !conversationId) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and CONVERSATION_ID to the conversation to read.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

async function main() {
    const messages = new ElasticEmailInbox.MessagesApi();
    const page = await messages.listConversationMessages(conversationId, { limit: 100 });

    let firstAttachment = null;
    for (const message of page.data) {
        console.log(`[${message.created_at.toISOString()}] ${message.direction} from ${message.from}: ${message.subject}`);
        console.log((message.text || '').trim().slice(0, 200));
        if (message.attachments.length > 0 && !firstAttachment) {
            firstAttachment = { messageId: message.id, attachment: message.attachments[0] };
        }
    }

    if (firstAttachment) {
        const download = await messages.getMessageAttachment(firstAttachment.messageId, firstAttachment.attachment.id);
        console.log(`Download ${download.data.filename} before ${download.data.expires_at.toISOString()}: ${download.data.download_url}`);
    }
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
export CONVERSATION_ID=...
node readConversation.js
```

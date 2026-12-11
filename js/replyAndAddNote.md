# Reply to a message and add an internal note

Replies to a message in its thread, then adds a note that only your team sees.

**Needs:** `messages:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:write` scope |
| `MESSAGE_ID` | the message to reply to |
| `CONVERSATION_ID` | its conversation, for the note |

## Code

```javascript
const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const { INBOX_API_KEY: apiKey, MESSAGE_ID: messageId, CONVERSATION_ID: conversationId } = process.env;
if (!apiKey || !messageId || !conversationId) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key, MESSAGE_ID to the message to reply to and CONVERSATION_ID to its conversation.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

async function main() {
    const messages = new ElasticEmailInbox.MessagesApi();

    const reply = await messages.replyToMessage(messageId, {
        replyToMessageRequest: {
            text: "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.",
        },
    });
    console.log(`Replied: ${reply.data.id}`);

    const note = await messages.addNote(conversationId, {
        addNoteRequest: { text: 'Refund issued in Stripe, ticket can close.' },
    });
    console.log(`Note added: ${note.data.id}`);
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
export MESSAGE_ID=...
export CONVERSATION_ID=...
node replyAndAddNote.js
```

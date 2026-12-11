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

```typescript
import { isAxiosError } from 'axios';
import { Configuration, MessagesApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const { INBOX_API_KEY: apiKey, MESSAGE_ID: messageId, CONVERSATION_ID: conversationId } = process.env;
if (!apiKey || !messageId || !conversationId) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key, MESSAGE_ID to the message to reply to and CONVERSATION_ID to its conversation.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

const main = async (): Promise<void> => {
    const messages = new MessagesApi(config);

    // replyToMessage(messageId, idempotencyKey, body)
    const { data: reply } = await messages.replyToMessage(messageId, undefined, {
        text: "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.",
    });
    console.log(`Replied: ${reply.data.id}`);

    // addNote(conversationId, idempotencyKey, body)
    const { data: note } = await messages.addNote(conversationId, undefined, {
        text: 'Refund issued in Stripe, ticket can close.',
    });
    console.log(`Note added: ${note.data.id}`);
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
export MESSAGE_ID=...
export CONVERSATION_ID=...
npx tsx replyAndAddNote.ts
```

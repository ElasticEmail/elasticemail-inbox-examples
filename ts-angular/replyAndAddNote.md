# Reply to a message and add an internal note

Replies to a message in its thread, then adds a note that only your team sees.

**Needs:** `messages:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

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
import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { MessagesService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function replyAndAddNote(): Promise<void> {
    const messages = inject(MessagesService);
    const messageId = process.env['MESSAGE_ID'];
    const conversationId = process.env['CONVERSATION_ID'];
    if (!messageId || !conversationId) {
        throw new Error('Set MESSAGE_ID to the message to reply to and CONVERSATION_ID to its conversation.');
    }

    // replyToMessage(messageId, idempotencyKey, body)
    const reply = await firstValueFrom(messages.replyToMessage(messageId, undefined, {
        text: "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.",
    }));
    console.log(`Replied: ${reply.data.id}`);

    // addNote(conversationId, idempotencyKey, body)
    const note = await firstValueFrom(messages.addNote(conversationId, undefined, {
        text: 'Refund issued in Stripe, ticket can close.',
    }));
    console.log(`Note added: ${note.data.id}`);
}
```

## Run

```bash
export INBOX_API_KEY=...
export MESSAGE_ID=...
export CONVERSATION_ID=...
npx tsx run.ts replyAndAddNote.ts
```

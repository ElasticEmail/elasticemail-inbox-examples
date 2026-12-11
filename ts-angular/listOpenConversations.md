# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` scope |
| `INBOX_ID` | the inbox to read |

## Code

```typescript
import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { ConversationsService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function listOpenConversations(): Promise<void> {
    const conversations = inject(ConversationsService);
    const inboxId = process.env['INBOX_ID'];
    if (!inboxId) {
        throw new Error('Set INBOX_ID to the inbox to read.');
    }

    let cursor: string | undefined;
    for (;;) {
        // Arguments are positional, in the order of the API's query parameters:
        // inboxId, status, then 10 filters left out, then limit and cursor.
        const page = await firstValueFrom(conversations.listConversations(
            inboxId, 'open',
            undefined, undefined, undefined, undefined, undefined,
            undefined, undefined, undefined, undefined, undefined,
            50, cursor,
        ));
        for (const conversation of page.data) {
            const count = conversation.message_count;
            console.log(`${conversation.id}  ${conversation.subject ?? '(no subject)'}  ${count} message${count === 1 ? '' : 's'}`);
        }
        if (!page.has_more || !page.next_cursor) {
            break;
        }
        cursor = page.next_cursor;
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
npx tsx run.ts listOpenConversations.ts
```

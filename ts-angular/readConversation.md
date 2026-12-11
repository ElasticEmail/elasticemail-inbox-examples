# Read a conversation and download an attachment

Prints the messages of one conversation, oldest first, and gets a download URL for the first attachment it finds. Download URLs expire after 5 minutes.

**Needs:** `conversations:read` and `messages:read` scopes. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` and `messages:read` scopes |
| `CONVERSATION_ID` | the conversation to read |

## Code

```typescript
import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { AttachmentMeta, MessagesService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function readConversation(): Promise<void> {
    const messages = inject(MessagesService);
    const conversationId = process.env['CONVERSATION_ID'];
    if (!conversationId) {
        throw new Error('Set CONVERSATION_ID to the conversation to read.');
    }

    // listConversationMessages(conversationId, includeNotes, limit, cursor)
    const page = await firstValueFrom(messages.listConversationMessages(conversationId, undefined, 100));

    let first: { messageId: string; attachment: AttachmentMeta } | undefined;
    for (const message of page.data) {
        console.log(`[${message.created_at}] ${message.direction} from ${message.from}: ${message.subject}`);
        console.log((message.text ?? '').trim().slice(0, 200));
        if (message.attachments.length > 0 && !first) {
            first = { messageId: message.id, attachment: message.attachments[0] };
        }
    }

    if (first) {
        const download = (await firstValueFrom(messages.getMessageAttachment(first.messageId, first.attachment.id))).data;
        console.log(`Download ${download.filename} before ${download.expires_at}: ${download.download_url}`);
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_ID=...
npx tsx run.ts readConversation.ts
```

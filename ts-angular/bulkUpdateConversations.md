# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

## Code

```typescript
import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { ConversationsService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function bulkUpdateConversations(): Promise<void> {
    const conversations = inject(ConversationsService);
    const conversationIds = (process.env['CONVERSATION_IDS'] ?? '').split(',').map((id) => id.trim()).filter(Boolean);
    const assigneeId = process.env['ASSIGNEE_ID'];
    if (conversationIds.length === 0 || !assigneeId) {
        throw new Error('Set CONVERSATION_IDS to comma-separated conversation ids and ASSIGNEE_ID to the agent to assign.');
    }

    const result = await firstValueFrom(conversations.batchUpdateConversations({
        conversation_ids: conversationIds,
        assignee_id: assigneeId,
        status: 'closed',
    }));
    console.log(`Updated ${result.data.succeeded} of ${conversationIds.length}`);
    for (const failure of result.data.failed) {
        console.log(`  ${failure.conversation_id}: ${failure.code}`);
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
npx tsx run.ts bulkUpdateConversations.ts
```

# Search messages

Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids.

**Needs:** `messages:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:read` scope |
| `QUERY` | what to search for |

## Code

```typescript
import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { SearchService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function searchMessages(): Promise<void> {
    const search = inject(SearchService);
    const query = process.env['QUERY'];
    if (!query) {
        throw new Error('Set QUERY to what to search for.');
    }

    const results = await firstValueFrom(search.searchMessages({ query, limit: 20 }));
    for (const hit of results.data) {
        console.log(`${hit.created_at}  ${hit.subject ?? '(no subject)'}  conversation ${hit.conversation_id}`);
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export QUERY=...
npx tsx run.ts searchMessages.ts
```

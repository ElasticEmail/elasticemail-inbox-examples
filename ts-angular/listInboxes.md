# List inboxes

Prints every inbox the key can see, with its id and address. The other examples need one of these ids.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

## Code

```typescript
import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { InboxesService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function listInboxes(): Promise<void> {
    const inboxes = inject(InboxesService);

    // listInboxes(type, limit, cursor)
    const page = await firstValueFrom(inboxes.listInboxes(undefined, 100));
    for (const inbox of page.data) {
        console.log(`${inbox.id}  ${inbox.email_address}  (${inbox.display_name ?? 'no name'})`);
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
npx tsx run.ts listInboxes.ts
```

# Follow the event feed

Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL.

**Needs:** `events:subscribe` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `events:subscribe` scope |
| `CONSUMER` | a name for this reader's checkpoint |

## Code

```typescript
import { inject } from '@angular/core';
import { HttpErrorResponse } from '@angular/common/http';
import { firstValueFrom } from 'rxjs';
import { EventsService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function followEvents(): Promise<void> {
    const events = inject(EventsService);
    const consumer = process.env['CONSUMER'] ?? 'example-reader';

    let after: string | undefined;
    try {
        after = (await firstValueFrom(events.getEventCheckpoint(consumer))).data.cursor;
    } catch (error) {
        if (!(error instanceof HttpErrorResponse) || error.status !== 404) {
            throw error;
        }
        // first run: start at the oldest event still kept (30 days)
    }

    for (;;) {
        // listEvents(after, since, types, inboxId, limit, wait). Holds up to 30 seconds when there is nothing new.
        const page = await firstValueFrom(events.listEvents(after, undefined, undefined, undefined, 100, 30));
        for (const event of page.data) {
            console.log(`${event.created_at}  ${event.type}  ${event.id}`);
        }
        if (page.next_cursor) {
            after = page.next_cursor;
            await firstValueFrom(events.putEventCheckpoint(consumer, { cursor: page.next_cursor }));
        }
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONSUMER=...
npx tsx run.ts followEvents.ts
```

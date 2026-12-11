# Follow the event feed

Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL.

**Needs:** `events:subscribe` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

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
import { isAxiosError } from 'axios';
import { Configuration, EventsApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const apiKey = process.env.INBOX_API_KEY;
if (!apiKey) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

const consumer = process.env.CONSUMER ?? 'example-reader';

const main = async (): Promise<void> => {
    const events = new EventsApi(config);

    let after: string | undefined;
    try {
        after = (await events.getEventCheckpoint(consumer)).data.data.cursor;
    } catch (error) {
        if (!isAxiosError(error) || error.response?.status !== 404) {
            throw error;
        }
        // first run: start at the oldest event still kept (30 days)
    }

    for (;;) {
        // listEvents(after, since, types, inboxId, limit, wait). Holds up to 30 seconds when there is nothing new.
        const { data: page } = await events.listEvents(after, undefined, undefined, undefined, 100, 30);
        for (const event of page.data) {
            console.log(`${event.created_at}  ${event.type}  ${event.id}`);
        }
        if (page.next_cursor) {
            after = page.next_cursor;
            await events.putEventCheckpoint(consumer, { cursor: page.next_cursor });
        }
    }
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
export CONSUMER=...
npx tsx followEvents.ts
```

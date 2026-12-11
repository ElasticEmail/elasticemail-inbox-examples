# List inboxes

Prints every inbox the key can see, with its id and address. The other examples need one of these ids.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

## Code

```typescript
import { isAxiosError } from 'axios';
import { Configuration, InboxesApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const apiKey = process.env.INBOX_API_KEY;
if (!apiKey) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

const main = async (): Promise<void> => {
    // listInboxes(type, limit, cursor)
    const { data: inboxes } = await new InboxesApi(config).listInboxes(undefined, 100);
    for (const inbox of inboxes.data) {
        console.log(`${inbox.id}  ${inbox.email_address}  (${inbox.display_name ?? 'no name'})`);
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
npx tsx listInboxes.ts
```

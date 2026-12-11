# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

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
import { isAxiosError } from 'axios';
import { Configuration, ConversationsApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const { INBOX_API_KEY: apiKey, INBOX_ID: inboxId } = process.env;
if (!apiKey || !inboxId) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and INBOX_ID to the inbox to read.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

const main = async (): Promise<void> => {
    const conversations = new ConversationsApi(config);
    let cursor: string | undefined;
    for (;;) {
        // Arguments are positional, in the order of the API's query parameters:
        // inboxId, status, then 10 filters left out, then limit and cursor.
        const { data: page } = await conversations.listConversations(
            inboxId, 'open',
            undefined, undefined, undefined, undefined, undefined,
            undefined, undefined, undefined, undefined, undefined,
            50, cursor,
        );
        for (const conversation of page.data) {
            const count = conversation.message_count;
            console.log(`${conversation.id}  ${conversation.subject ?? '(no subject)'}  ${count} message${count === 1 ? '' : 's'}`);
        }
        if (!page.has_more || !page.next_cursor) {
            break;
        }
        cursor = page.next_cursor;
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
export INBOX_ID=...
npx tsx listOpenConversations.ts
```

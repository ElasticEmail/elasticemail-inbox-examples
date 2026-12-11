# Handle errors and rate limits

Reads the problem body of a failed call: its stable `code`, the `remedies` and the `request_id`. On `rate_limited` it waits for `Retry-After` and tries once more.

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
import { Configuration, InboxesApi, Problem } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const apiKey = process.env.INBOX_API_KEY;
if (!apiKey) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
    process.exit(1);
}
const inboxesApi = new InboxesApi(new Configuration({ accessToken: apiKey }));
const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

const main = async (): Promise<void> => {
    try {
        let response;
        try {
            response = await inboxesApi.listInboxes(undefined, 10);
        } catch (error) {
            if (!isAxiosError(error) || error.response?.status !== 429) {
                throw error;
            }
            await sleep(Number(error.response.headers['retry-after'] ?? 1) * 1000);
            response = await inboxesApi.listInboxes(undefined, 10);
        }
        console.log(`${response.data.data.length} inboxes`);
    } catch (error) {
        if (!isAxiosError(error) || !error.response) {
            throw error; // no response: a network error or a timeout
        }
        const problem = error.response.data as Partial<Problem>;
        console.log(`${error.response.status} ${problem.code}: ${problem.detail}`);
        for (const remedy of problem.remedies ?? []) {
            console.log(`  - ${remedy.summary}`);
        }
        console.log(`request_id: ${problem.request_id} (quote it to support)`);
    }
};

main().catch((error: unknown) => {
    console.error(error);
    process.exit(1);
});
```

## Run

```bash
export INBOX_API_KEY=...
npx tsx handleErrors.ts
```

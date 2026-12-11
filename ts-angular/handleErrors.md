# Handle errors and rate limits

Reads the problem body of a failed call: its stable `code`, the `remedies` and the `request_id`. On `rate_limited` it waits for `Retry-After` and tries once more.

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
import { HttpErrorResponse } from '@angular/common/http';
import { firstValueFrom } from 'rxjs';
import { InboxesService, Problem } from '@elasticemail/elasticemail-inbox-client-ts-angular';

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

export async function handleErrors(): Promise<void> {
    const inboxes = inject(InboxesService);
    const listInboxes = () => firstValueFrom(inboxes.listInboxes(undefined, 10));

    try {
        let page;
        try {
            page = await listInboxes();
        } catch (error) {
            if (!(error instanceof HttpErrorResponse) || error.status !== 429) {
                throw error;
            }
            await sleep(Number(error.headers.get('Retry-After') ?? 1) * 1000);
            page = await listInboxes();
        }
        console.log(`${page.data.length} inboxes`);
    } catch (error) {
        if (!(error instanceof HttpErrorResponse) || error.status === 0) {
            throw error; // status 0: no response, a network error
        }
        const problem = (error.error ?? {}) as Partial<Problem>;
        console.log(`${error.status} ${problem.code}: ${problem.detail}`);
        for (const remedy of problem.remedies ?? []) {
            console.log(`  - ${remedy.summary}`);
        }
        console.log(`request_id: ${problem.request_id} (quote it to support)`);
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
npx tsx run.ts handleErrors.ts
```

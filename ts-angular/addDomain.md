# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. Each example is a function that injects SDK services, so it runs inside Angular's injector: in your app's server code, or from the command line with `run.ts`, which starts the injector without an app. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```typescript
import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { DomainsService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function addDomain(): Promise<void> {
    const domains = inject(DomainsService);
    const name = process.env['DOMAIN'];
    if (!name) {
        throw new Error('Set DOMAIN to the domain to add, e.g. support.example.com.');
    }

    const domain = (await firstValueFrom(domains.createDomain({ name }))).data;
    console.log(`Create these DNS records for ${domain.name}:`);
    for (const record of domain.dns_records) {
        console.log(`  ${record.type.padEnd(5)} ${record.name}  ${record.value}`);
    }

    const checked = (await firstValueFrom(domains.verifyDomain(domain.id))).data;
    console.log(`Status: ${checked.status}`);
    for (const record of checked.dns_records) {
        console.log(`  ${record.verified ? 'ok     ' : 'missing'} ${record.purpose}`);
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
npx tsx run.ts addDomain.ts
```

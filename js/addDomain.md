# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```javascript
const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const { INBOX_API_KEY: apiKey, DOMAIN: name } = process.env;
if (!apiKey || !name) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and DOMAIN to the domain to add.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

async function main() {
    const domains = new ElasticEmailInbox.DomainsApi();
    const domain = (await domains.createDomain({ name })).data;

    console.log(`Create these DNS records for ${domain.name}:`);
    for (const record of domain.dns_records) {
        console.log(`  ${record.type.padEnd(5)} ${record.name}  ${record.value}`);
    }

    const checked = (await domains.verifyDomain(domain.id)).data;
    console.log(`Status: ${checked.status}`);
    for (const record of checked.dns_records) {
        console.log(`  ${record.verified ? 'ok     ' : 'missing'} ${record.purpose}`);
    }
}

main().catch((error) => {
    // API errors carry the HTTP status and the problem body.
    console.error(error.status ? `${error.status} ${JSON.stringify(error.body)}` : error);
    process.exit(1);
});
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
node addDomain.js
```

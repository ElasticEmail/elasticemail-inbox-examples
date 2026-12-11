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

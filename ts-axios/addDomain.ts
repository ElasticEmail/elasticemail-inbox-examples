import { isAxiosError } from 'axios';
import { Configuration, DomainsApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const { INBOX_API_KEY: apiKey, DOMAIN: name } = process.env;
if (!apiKey || !name) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and DOMAIN to the domain to add.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

const main = async (): Promise<void> => {
    const domains = new DomainsApi(config);
    const domain = (await domains.createDomain({ name: name })).data.data;

    console.log(`Create these DNS records for ${domain.name}:`);
    for (const record of domain.dns_records) {
        console.log(`  ${record.type.padEnd(5)} ${record.name}  ${record.value}`);
    }

    const checked = (await domains.verifyDomain(domain.id)).data.data;
    console.log(`Status: ${checked.status}`);
    for (const record of checked.dns_records) {
        console.log(`  ${record.verified ? 'ok     ' : 'missing'} ${record.purpose}`);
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

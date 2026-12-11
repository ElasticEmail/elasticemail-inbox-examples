import { isAxiosError } from 'axios';
import { Configuration, SearchApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const { INBOX_API_KEY: apiKey, QUERY: query } = process.env;
if (!apiKey || !query) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and QUERY to what to search for.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

const main = async (): Promise<void> => {
    const { data: results } = await new SearchApi(config).searchMessages({ query: query, limit: 20 });
    for (const hit of results.data) {
        console.log(`${hit.created_at}  ${hit.subject ?? '(no subject)'}  conversation ${hit.conversation_id}`);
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

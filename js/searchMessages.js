const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const { INBOX_API_KEY: apiKey, QUERY: query } = process.env;
if (!apiKey || !query) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and QUERY to what to search for.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

async function main() {
    const results = await new ElasticEmailInbox.SearchApi().searchMessages({ query, limit: 20 });
    for (const hit of results.data) {
        console.log(`${hit.created_at.toISOString()}  ${hit.subject || '(no subject)'}  conversation ${hit.conversation_id}`);
    }
}

main().catch((error) => {
    // API errors carry the HTTP status and the problem body.
    console.error(error.status ? `${error.status} ${JSON.stringify(error.body)}` : error);
    process.exit(1);
});

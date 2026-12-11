const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const apiKey = process.env.INBOX_API_KEY;
if (!apiKey) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

const inboxesApi = new ElasticEmailInbox.InboxesApi();
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function main() {
    try {
        let inboxes;
        try {
            inboxes = await inboxesApi.listInboxes({ limit: 10 });
        } catch (error) {
            if (error.status !== 429) {
                throw error;
            }
            await sleep(Number(error.response.headers['retry-after'] || 1) * 1000);
            inboxes = await inboxesApi.listInboxes({ limit: 10 });
        }
        console.log(`${inboxes.data.length} inboxes`);
    } catch (error) {
        if (!error.status) {
            throw error; // no response: a network error or a timeout
        }
        const problem = error.body || {};
        console.log(`${error.status} ${problem.code}: ${problem.detail}`);
        for (const remedy of problem.remedies || []) {
            console.log(`  - ${remedy.summary}`);
        }
        console.log(`request_id: ${problem.request_id} (quote it to support)`);
    }
}

main().catch((error) => {
    console.error(error);
    process.exit(1);
});

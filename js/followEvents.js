const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const apiKey = process.env.INBOX_API_KEY;
if (!apiKey) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

const consumer = process.env.CONSUMER || 'example-reader';

async function main() {
    const events = new ElasticEmailInbox.EventsApi();

    let after;
    try {
        after = (await events.getEventCheckpoint(consumer)).data.cursor;
    } catch (error) {
        if (error.status !== 404) {
            throw error;
        }
        // first run: start at the oldest event still kept (30 days)
    }

    for (;;) {
        // Holds up to 30 seconds when there is nothing new.
        const page = await events.listEvents({ after, limit: 100, wait: 30 });
        for (const event of page.data) {
            const item = event.getActualInstance();
            console.log(`${item.created_at}  ${item.type}  ${item.id}`);
        }
        if (page.next_cursor) {
            after = page.next_cursor;
            await events.putEventCheckpoint(consumer, { cursor: after });
        }
    }
}

main().catch((error) => {
    // API errors carry the HTTP status and the problem body.
    console.error(error.status ? `${error.status} ${JSON.stringify(error.body)}` : error);
    process.exit(1);
});

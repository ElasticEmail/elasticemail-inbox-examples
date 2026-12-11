const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const { INBOX_API_KEY: apiKey, INBOX_ID: inboxId } = process.env;
if (!apiKey || !inboxId) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key and INBOX_ID to the inbox to read.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

async function main() {
    const conversations = new ElasticEmailInbox.ConversationsApi();
    let cursor;
    for (;;) {
        const page = await conversations.listConversations({ inboxId, status: 'open', limit: 50, cursor });
        for (const conversation of page.data) {
            const count = conversation.message_count;
            console.log(`${conversation.id}  ${conversation.subject || '(no subject)'}  ${count} message${count === 1 ? '' : 's'}`);
        }
        if (!page.has_more) {
            break;
        }
        cursor = page.next_cursor;
    }
}

main().catch((error) => {
    // API errors carry the HTTP status and the problem body.
    console.error(error.status ? `${error.status} ${JSON.stringify(error.body)}` : error);
    process.exit(1);
});

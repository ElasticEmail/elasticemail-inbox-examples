const ElasticEmailInbox = require('@elasticemail/elasticemail-inbox-client');

const { INBOX_API_KEY: apiKey, CONVERSATION_IDS: idList, ASSIGNEE_ID: assigneeId } = process.env;
if (!apiKey || !idList || !assigneeId) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key, CONVERSATION_IDS to comma-separated conversation ids and ASSIGNEE_ID to the agent to assign.');
    process.exit(1);
}
ElasticEmailInbox.ApiClient.instance.authentications.ApiKeyBearer.accessToken = apiKey;

const conversationIds = idList.split(',').map((id) => id.trim()).filter(Boolean);

async function main() {
    const conversations = new ElasticEmailInbox.ConversationsApi();
    const result = await conversations.batchUpdateConversations({
        conversation_ids: conversationIds,
        assignee_id: assigneeId,
        status: 'closed',
    });
    console.log(`Updated ${result.data.succeeded} of ${conversationIds.length}`);
    for (const failure of result.data.failed) {
        console.log(`  ${failure.conversation_id}: ${failure.code}`);
    }
}

main().catch((error) => {
    // API errors carry the HTTP status and the problem body.
    console.error(error.status ? `${error.status} ${JSON.stringify(error.body)}` : error);
    process.exit(1);
});

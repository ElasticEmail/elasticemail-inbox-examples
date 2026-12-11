# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

## Code

```typescript
import { isAxiosError } from 'axios';
import { Configuration, ConversationsApi } from '@elasticemail/elasticemail-inbox-client-ts-axios';

const { INBOX_API_KEY: apiKey, CONVERSATION_IDS: idList, ASSIGNEE_ID: assigneeId } = process.env;
if (!apiKey || !idList || !assigneeId) {
    console.error('Set INBOX_API_KEY to an Elastic Email Inbox API key, CONVERSATION_IDS to comma-separated conversation ids and ASSIGNEE_ID to the agent to assign.');
    process.exit(1);
}
const config = new Configuration({ accessToken: apiKey });

const conversationIds = idList.split(',').map((id) => id.trim()).filter(Boolean);

const main = async (): Promise<void> => {
    const conversations = new ConversationsApi(config);
    const { data: result } = await conversations.batchUpdateConversations({
        conversation_ids: conversationIds,
        assignee_id: assigneeId,
        status: 'closed',
    });
    console.log(`Updated ${result.data.succeeded} of ${conversationIds.length}`);
    for (const failure of result.data.failed) {
        console.log(`  ${failure.conversation_id}: ${failure.code}`);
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
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
npx tsx bulkUpdateConversations.ts
```

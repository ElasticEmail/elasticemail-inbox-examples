# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Node.js 20 or later. From this folder:

```bash
npm install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` scope |
| `INBOX_ID` | the inbox to read |

## Code

```javascript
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
```

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
node listOpenConversations.js
```

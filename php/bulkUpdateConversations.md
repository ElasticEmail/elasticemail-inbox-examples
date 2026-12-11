# Assign and close conversations in bulk

Applies one change to up to 100 conversations in a single call and prints which ones failed and why. One failure doesn't stop the rest.

**Needs:** `conversations:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:write` scope |
| `CONVERSATION_IDS` | comma-separated conversation ids |
| `ASSIGNEE_ID` | the agent to assign |

## Code

```php
<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\ConversationsApi;
use ElasticEmail\Inbox\Configuration;
use ElasticEmail\Inbox\Model\BatchUpdateConversationsRequest;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$conversationIds = array_values(array_filter(array_map('trim', explode(',', getenv('CONVERSATION_IDS') ?: ''))));
$assigneeId = getenv('ASSIGNEE_ID') ?: throw new RuntimeException('Set ASSIGNEE_ID.');

$conversations = new ConversationsApi(new Client(), $config);
$result = $conversations->batchUpdateConversations(new BatchUpdateConversationsRequest([
    'conversation_ids' => $conversationIds,
    'assignee_id' => $assigneeId,
    'status' => 'closed',
]))->getData();

printf("Updated %d of %d\n", $result->getSucceeded(), count($conversationIds));
foreach ($result->getFailed() as $failure) {
    printf("  %s: %s\n", $failure->getConversationId(), $failure->getCode());
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONVERSATION_IDS=...
export ASSIGNEE_ID=...
php bulkUpdateConversations.php
```

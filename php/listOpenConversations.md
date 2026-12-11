# Page through open conversations

Lists the open conversations of one inbox, 50 at a time, following `next_cursor` until `has_more` is false.

**Needs:** `conversations:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `conversations:read` scope |
| `INBOX_ID` | the inbox to read |

## Code

```php
<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\ConversationsApi;
use ElasticEmail\Inbox\Configuration;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$inboxId = getenv('INBOX_ID') ?: throw new RuntimeException('Set INBOX_ID.');

$conversations = new ConversationsApi(new Client(), $config);

$cursor = null;
do {
    $page = $conversations->listConversations(inbox_id: $inboxId, status: 'open', limit: 50, cursor: $cursor);
    foreach ($page->getData() as $conversation) {
        $count = $conversation->getMessageCount();
        printf(
            "%s  %s  %d message%s\n",
            $conversation->getId(),
            $conversation->getSubject() ?? '(no subject)',
            $count,
            $count === 1 ? '' : 's'
        );
    }
    $cursor = $page->getNextCursor();
} while ($page->getHasMore());
```

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
php listOpenConversations.php
```

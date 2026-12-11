# Search messages

Runs a full-text search over subjects and bodies and prints the matching messages with their conversation ids.

**Needs:** `messages:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:read` scope |
| `QUERY` | what to search for |

## Code

```php
<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\SearchApi;
use ElasticEmail\Inbox\Configuration;
use ElasticEmail\Inbox\Model\SearchMessagesRequest;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$query = getenv('QUERY') ?: throw new RuntimeException('Set QUERY.');

$search = new SearchApi(new Client(), $config);
$results = $search->searchMessages(new SearchMessagesRequest(['query' => $query, 'limit' => 20]));

foreach ($results->getData() as $hit) {
    printf(
        "%s  %s  conversation %s\n",
        $hit->getCreatedAt()->format(DATE_ATOM),
        $hit->getSubject() ?? '(no subject)',
        $hit->getConversationId()
    );
}
```

## Run

```bash
export INBOX_API_KEY=...
export QUERY=...
php searchMessages.php
```

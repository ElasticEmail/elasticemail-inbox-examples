# Handle errors and rate limits

Reads the problem body of a failed call: its stable `code`, the `remedies` and the `request_id`. On `rate_limited` it waits for `Retry-After` and tries once more.

**Needs:** `inboxes:read` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `inboxes:read` scope |

## Code

```php
<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\InboxesApi;
use ElasticEmail\Inbox\ApiException;
use ElasticEmail\Inbox\Configuration;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$inboxes = new InboxesApi(new Client(), $config);

try {
    try {
        $page = $inboxes->listInboxes(limit: 10);
    } catch (ApiException $e) {
        if ($e->getCode() !== 429) {
            throw $e;
        }
        $headers = array_change_key_case($e->getResponseHeaders() ?? [], CASE_LOWER);
        sleep((int) ($headers['retry-after'][0] ?? 1));
        $page = $inboxes->listInboxes(limit: 10);
    }
    printf("%d inboxes\n", count($page->getData()));
} catch (ApiException $e) {
    $problem = json_decode($e->getResponseBody() ?? '', true) ?? [];
    printf("%d %s: %s\n", $e->getCode(), $problem['code'] ?? '', $problem['detail'] ?? '');
    foreach ($problem['remedies'] ?? [] as $remedy) {
        printf("  - %s\n", $remedy['summary']);
    }
    printf("request_id: %s (quote it to support)\n", $problem['request_id'] ?? '');
}
```

## Run

```bash
export INBOX_API_KEY=...
php handleErrors.php
```

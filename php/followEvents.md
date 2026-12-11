# Follow the event feed

Long-polls the event feed and saves a checkpoint after each batch, so a restart continues where it stopped. An alternative to webhooks when you can't expose a public URL.

**Needs:** `events:subscribe` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `events:subscribe` scope |
| `CONSUMER` | a name for this reader's checkpoint |

## Code

```php
<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\EventsApi;
use ElasticEmail\Inbox\ApiException;
use ElasticEmail\Inbox\Configuration;
use ElasticEmail\Inbox\Model\PutEventCheckpointRequest;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$consumer = getenv('CONSUMER') ?: 'example-reader';

$http = new Client();
$events = new EventsApi($http, $config);

try {
    $after = $events->getEventCheckpoint($consumer)->getData()->getCursor();
} catch (ApiException $e) {
    if ($e->getCode() !== 404) {
        throw $e;
    }
    $after = null; // first run: start at the oldest event still kept (30 days)
}

while (true) {
    // Holds up to 30 seconds when there is nothing new. The page is decoded as plain JSON because
    // listEvents() can't map every event type onto its Event model yet; listEventsRequest() builds
    // the same signed request.
    $response = $http->send($events->listEventsRequest(after: $after, limit: 100, wait: 30));
    $page = json_decode((string) $response->getBody());
    foreach ($page->data as $event) {
        printf("%s  %s  %s\n", $event->created_at, $event->type, $event->id);
    }
    if ($page->next_cursor) {
        $after = $page->next_cursor;
        $events->putEventCheckpoint($consumer, new PutEventCheckpointRequest(['cursor' => $after]));
    }
}
```

## Run

```bash
export INBOX_API_KEY=...
export CONSUMER=...
php followEvents.php
```

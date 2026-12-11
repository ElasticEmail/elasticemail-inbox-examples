# Create a webhook endpoint

Registers an https endpoint for new and failed messages and prints its signing secret. The secret is shown only in this response, so store it right away.

**Needs:** `webhooks:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `webhooks:write` scope |
| `WEBHOOK_URL` | your public https endpoint |

## Code

```php
<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\WebhooksApi;
use ElasticEmail\Inbox\Configuration;
use ElasticEmail\Inbox\Model\CreateWebhookRequest;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$url = getenv('WEBHOOK_URL') ?: throw new RuntimeException('Set WEBHOOK_URL.');

$webhooks = new WebhooksApi(new Client(), $config);
$created = $webhooks->createWebhook(new CreateWebhookRequest([
    'url' => $url,
    'event_types' => ['message.received', 'message.failed'],
    'description' => 'Order desk',
]))->getData();

printf("Webhook %s created.\n", $created->getId());
// Shown only now. Store it as INBOX_WEBHOOK_SECRET for verifyWebhook.php.
printf("Signing secret: %s\n", $created->getSecret());
```

## Run

```bash
export INBOX_API_KEY=...
export WEBHOOK_URL=...
php createWebhook.php
```

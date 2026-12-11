# List inboxes

Prints every inbox the key can see, with its id and address. The other examples need one of these ids.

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
use ElasticEmail\Inbox\Configuration;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$inboxes = new InboxesApi(new Client(), $config);

foreach ($inboxes->listInboxes(limit: 100)->getData() as $inbox) {
    printf("%s  %s  (%s)\n", $inbox->getId(), $inbox->getEmailAddress(), $inbox->getDisplayName() ?? 'no name');
}
```

## Run

```bash
export INBOX_API_KEY=...
php listInboxes.php
```

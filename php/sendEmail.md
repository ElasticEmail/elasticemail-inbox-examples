# Send an email with an idempotency key

Sends a new email from an inbox. The `Idempotency-Key` makes a retry after a timeout safe: the API returns the first result instead of sending twice.

**Needs:** `messages:send` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `messages:send` scope |
| `INBOX_ID` | the inbox to send from |
| `TO_ADDRESS` | where to send the test email |

## Code

```php
<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\MessagesApi;
use ElasticEmail\Inbox\Configuration;
use ElasticEmail\Inbox\Model\SendEmailRequest;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$inboxId = getenv('INBOX_ID') ?: throw new RuntimeException('Set INBOX_ID.');
$toAddress = getenv('TO_ADDRESS') ?: throw new RuntimeException('Set TO_ADDRESS.');

// One key per email. Reuse it only to retry this same send.
$idempotencyKey = bin2hex(random_bytes(16));

$messages = new MessagesApi(new Client(), $config);
$sent = $messages->sendEmail(
    $inboxId,
    new SendEmailRequest([
        'to' => [$toAddress],
        'subject' => 'Your order has shipped',
        'text' => 'Hi, your order A-1042 is on its way.',
    ]),
    $idempotencyKey
)->getData();

printf("Sent message %s in conversation %s (%s)\n", $sent->getId(), $sent->getConversationId(), $sent->getStatus());
```

The inbox's domain must be verified before it can send. A new conversation is created for the email, and its id is in the response.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_ID=...
export TO_ADDRESS=...
php sendEmail.php
```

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

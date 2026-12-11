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

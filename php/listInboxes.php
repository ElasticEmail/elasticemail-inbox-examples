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

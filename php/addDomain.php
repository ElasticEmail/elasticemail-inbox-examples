<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\DomainsApi;
use ElasticEmail\Inbox\Configuration;
use ElasticEmail\Inbox\Model\CreateDomainRequest;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$name = getenv('DOMAIN') ?: throw new RuntimeException('Set DOMAIN.');

$domains = new DomainsApi(new Client(), $config);
$domain = $domains->createDomain(new CreateDomainRequest(['name' => $name]))->getData();

printf("Create these DNS records for %s:\n", $domain->getName());
foreach ($domain->getDnsRecords() as $record) {
    printf("  %-5s %s  %s\n", $record->getType(), $record->getName(), $record->getValue());
}

$checked = $domains->verifyDomain($domain->getId())->getData();
printf("Status: %s\n", $checked->getStatus());
foreach ($checked->getDnsRecords() as $record) {
    printf("  %s %s\n", $record->getVerified() ? 'ok     ' : 'missing', $record->getPurpose());
}

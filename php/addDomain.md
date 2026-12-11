# Add and verify a custom domain

Adds a domain, prints the DNS records to create, then asks the API to check them. Verification passes once the records are visible in DNS, which can take a while.

**Needs:** `domains:write` scope. Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

PHP 8.1 or later and [Composer](https://getcomposer.org). From this folder:

```bash
composer install
```

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with `domains:write` scope |
| `DOMAIN` | the domain to add, e.g. support.example.com |

## Code

```php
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
```

## Run

```bash
export INBOX_API_KEY=...
export DOMAIN=...
php addDomain.php
```

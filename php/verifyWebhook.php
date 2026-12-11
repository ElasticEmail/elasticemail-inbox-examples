<?php
// `php verifyWebhook.php` starts PHP's built-in web server on port 8080 with this file as the router.
// In production, put the same code behind your web server or framework route.
if (PHP_SAPI === 'cli') {
    passthru(escapeshellarg(PHP_BINARY) . ' -S 0.0.0.0:8080 ' . escapeshellarg(__FILE__), $status);
    exit($status);
}

require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Webhooks;

$secret = getenv('INBOX_WEBHOOK_SECRET') ?: throw new RuntimeException('Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.');

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    return;
}

$rawBody = file_get_contents('php://input');
if (!Webhooks::verify($secret, getallheaders(), $rawBody)) {
    http_response_code(401);
    return;
}

$event = json_decode($rawBody, true);
// Deliveries can repeat: keep the ids you've handled in a database and skip the ones you've seen.
file_put_contents('php://stderr', sprintf("%s for inbox %s\n", $event['type'], $event['inbox_id'] ?? '-'));

http_response_code(204);

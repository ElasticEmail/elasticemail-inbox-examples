<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\MessagesApi;
use ElasticEmail\Inbox\Configuration;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$conversationId = getenv('CONVERSATION_ID') ?: throw new RuntimeException('Set CONVERSATION_ID.');

$messages = new MessagesApi(new Client(), $config);
$page = $messages->listConversationMessages($conversationId, limit: 100);

$firstAttachment = null;
foreach ($page->getData() as $message) {
    printf(
        "[%s] %s from %s: %s\n",
        $message->getCreatedAt()->format(DATE_ATOM),
        $message->getDirection(),
        $message->getFrom(),
        $message->getSubject()
    );
    echo substr(trim($message->getText() ?? ''), 0, 200), "\n";
    if ($firstAttachment === null && $message->getAttachments()) {
        $firstAttachment = [$message->getId(), $message->getAttachments()[0]];
    }
}

if ($firstAttachment !== null) {
    [$messageId, $attachment] = $firstAttachment;
    $download = $messages->getMessageAttachment($messageId, $attachment->getId())->getData();
    printf(
        "Download %s before %s: %s\n",
        $download->getFilename(),
        $download->getExpiresAt()->format(DATE_ATOM),
        $download->getDownloadUrl()
    );
}

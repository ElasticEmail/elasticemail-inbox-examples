<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\MessagesApi;
use ElasticEmail\Inbox\Configuration;
use ElasticEmail\Inbox\Model\AddNoteRequest;
use ElasticEmail\Inbox\Model\ReplyToMessageRequest;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$messageId = getenv('MESSAGE_ID') ?: throw new RuntimeException('Set MESSAGE_ID.');
$conversationId = getenv('CONVERSATION_ID') ?: throw new RuntimeException('Set CONVERSATION_ID.');

$messages = new MessagesApi(new Client(), $config);

$reply = $messages->replyToMessage(
    $messageId,
    reply_to_message_request: new ReplyToMessageRequest([
        'text' => "Thanks, we've refunded the order. It shows on your statement in 3 to 5 days.",
    ])
);
printf("Replied: %s\n", $reply->getData()->getId());

$note = $messages->addNote(
    $conversationId,
    add_note_request: new AddNoteRequest(['text' => 'Refund issued in Stripe, ticket can close.'])
);
printf("Note added: %s\n", $note->getData()->getId());

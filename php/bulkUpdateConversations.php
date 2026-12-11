<?php
require __DIR__ . '/vendor/autoload.php';

use ElasticEmail\Inbox\Api\ConversationsApi;
use ElasticEmail\Inbox\Configuration;
use ElasticEmail\Inbox\Model\BatchUpdateConversationsRequest;
use GuzzleHttp\Client;

$apiKey = getenv('INBOX_API_KEY') ?: throw new RuntimeException('Set INBOX_API_KEY to an Elastic Email Inbox API key.');
$config = (new Configuration())->setAccessToken($apiKey);

$conversationIds = array_values(array_filter(array_map('trim', explode(',', getenv('CONVERSATION_IDS') ?: ''))));
$assigneeId = getenv('ASSIGNEE_ID') ?: throw new RuntimeException('Set ASSIGNEE_ID.');

$conversations = new ConversationsApi(new Client(), $config);
$result = $conversations->batchUpdateConversations(new BatchUpdateConversationsRequest([
    'conversation_ids' => $conversationIds,
    'assignee_id' => $assigneeId,
    'status' => 'closed',
]))->getData();

printf("Updated %d of %d\n", $result->getSucceeded(), count($conversationIds));
foreach ($result->getFailed() as $failure) {
    printf("  %s: %s\n", $failure->getConversationId(), $failure->getCode());
}

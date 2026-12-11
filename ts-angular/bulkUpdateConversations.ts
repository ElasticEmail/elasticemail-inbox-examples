import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { ConversationsService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function bulkUpdateConversations(): Promise<void> {
    const conversations = inject(ConversationsService);
    const conversationIds = (process.env['CONVERSATION_IDS'] ?? '').split(',').map((id) => id.trim()).filter(Boolean);
    const assigneeId = process.env['ASSIGNEE_ID'];
    if (conversationIds.length === 0 || !assigneeId) {
        throw new Error('Set CONVERSATION_IDS to comma-separated conversation ids and ASSIGNEE_ID to the agent to assign.');
    }

    const result = await firstValueFrom(conversations.batchUpdateConversations({
        conversation_ids: conversationIds,
        assignee_id: assigneeId,
        status: 'closed',
    }));
    console.log(`Updated ${result.data.succeeded} of ${conversationIds.length}`);
    for (const failure of result.data.failed) {
        console.log(`  ${failure.conversation_id}: ${failure.code}`);
    }
}

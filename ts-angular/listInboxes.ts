import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { InboxesService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function listInboxes(): Promise<void> {
    const inboxes = inject(InboxesService);

    // listInboxes(type, limit, cursor)
    const page = await firstValueFrom(inboxes.listInboxes(undefined, 100));
    for (const inbox of page.data) {
        console.log(`${inbox.id}  ${inbox.email_address}  (${inbox.display_name ?? 'no name'})`);
    }
}

import { inject } from '@angular/core';
import { HttpErrorResponse } from '@angular/common/http';
import { firstValueFrom } from 'rxjs';
import { EventsService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function followEvents(): Promise<void> {
    const events = inject(EventsService);
    const consumer = process.env['CONSUMER'] ?? 'example-reader';

    let after: string | undefined;
    try {
        after = (await firstValueFrom(events.getEventCheckpoint(consumer))).data.cursor;
    } catch (error) {
        if (!(error instanceof HttpErrorResponse) || error.status !== 404) {
            throw error;
        }
        // first run: start at the oldest event still kept (30 days)
    }

    for (;;) {
        // listEvents(after, since, types, inboxId, limit, wait). Holds up to 30 seconds when there is nothing new.
        const page = await firstValueFrom(events.listEvents(after, undefined, undefined, undefined, 100, 30));
        for (const event of page.data) {
            console.log(`${event.created_at}  ${event.type}  ${event.id}`);
        }
        if (page.next_cursor) {
            after = page.next_cursor;
            await firstValueFrom(events.putEventCheckpoint(consumer, { cursor: page.next_cursor }));
        }
    }
}

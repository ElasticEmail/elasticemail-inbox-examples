import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { SearchService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function searchMessages(): Promise<void> {
    const search = inject(SearchService);
    const query = process.env['QUERY'];
    if (!query) {
        throw new Error('Set QUERY to what to search for.');
    }

    const results = await firstValueFrom(search.searchMessages({ query, limit: 20 }));
    for (const hit of results.data) {
        console.log(`${hit.created_at}  ${hit.subject ?? '(no subject)'}  conversation ${hit.conversation_id}`);
    }
}

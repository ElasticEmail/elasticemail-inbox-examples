import { inject } from '@angular/core';
import { HttpErrorResponse } from '@angular/common/http';
import { firstValueFrom } from 'rxjs';
import { InboxesService, Problem } from '@elasticemail/elasticemail-inbox-client-ts-angular';

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

export async function handleErrors(): Promise<void> {
    const inboxes = inject(InboxesService);
    const listInboxes = () => firstValueFrom(inboxes.listInboxes(undefined, 10));

    try {
        let page;
        try {
            page = await listInboxes();
        } catch (error) {
            if (!(error instanceof HttpErrorResponse) || error.status !== 429) {
                throw error;
            }
            await sleep(Number(error.headers.get('Retry-After') ?? 1) * 1000);
            page = await listInboxes();
        }
        console.log(`${page.data.length} inboxes`);
    } catch (error) {
        if (!(error instanceof HttpErrorResponse) || error.status === 0) {
            throw error; // status 0: no response, a network error
        }
        const problem = (error.error ?? {}) as Partial<Problem>;
        console.log(`${error.status} ${problem.code}: ${problem.detail}`);
        for (const remedy of problem.remedies ?? []) {
            console.log(`  - ${remedy.summary}`);
        }
        console.log(`request_id: ${problem.request_id} (quote it to support)`);
    }
}

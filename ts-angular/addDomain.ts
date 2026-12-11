import { inject } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { DomainsService } from '@elasticemail/elasticemail-inbox-client-ts-angular';

export async function addDomain(): Promise<void> {
    const domains = inject(DomainsService);
    const name = process.env['DOMAIN'];
    if (!name) {
        throw new Error('Set DOMAIN to the domain to add, e.g. support.example.com.');
    }

    const domain = (await firstValueFrom(domains.createDomain({ name }))).data;
    console.log(`Create these DNS records for ${domain.name}:`);
    for (const record of domain.dns_records) {
        console.log(`  ${record.type.padEnd(5)} ${record.name}  ${record.value}`);
    }

    const checked = (await firstValueFrom(domains.verifyDomain(domain.id))).data;
    console.log(`Status: ${checked.status}`);
    for (const record of checked.dns_records) {
        console.log(`  ${record.verified ? 'ok     ' : 'missing'} ${record.purpose}`);
    }
}

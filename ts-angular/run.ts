// Runs one example outside an Angular app: npx tsx run.ts listInboxes.ts
// It starts Angular's injector without rendering anything, provides HttpClient and the API key,
// and calls the example's exported function in that injection context.
import '@angular/compiler';
import { enableProdMode, provideExperimentalZonelessChangeDetection, runInInjectionContext } from '@angular/core';
import { provideHttpClient, withFetch } from '@angular/common/http';
import { createApplication } from '@angular/platform-browser';
import { Configuration } from '@elasticemail/elasticemail-inbox-client-ts-angular';

const file = process.argv[2];
const apiKey = process.env['INBOX_API_KEY'];
if (!file || !apiKey) {
    console.error('Usage: INBOX_API_KEY=cdk_live_... npx tsx run.ts <example>.ts');
    process.exit(1);
}

const name = file.replace(/^.*\//, '').replace(/\.ts$/, '');
const example = (await import(`./${name}.ts`))[name] as () => Promise<void>;

enableProdMode();
const app = await createApplication({
    providers: [
        provideExperimentalZonelessChangeDetection(),
        provideHttpClient(withFetch()),
        { provide: Configuration, useValue: new Configuration({ credentials: { ApiKeyBearer: apiKey } }) },
    ],
});

try {
    await runInInjectionContext(app.injector, example);
} catch (error) {
    console.error(error);
    process.exitCode = 1;
} finally {
    app.destroy();
}

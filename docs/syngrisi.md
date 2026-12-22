# Syngrisi visual regression

Syngrisi is deployed as part of the root Compose project, using the upstream project's documented Docker installation pattern and Playwright SDK.

## Services and data

- `syngrisi`: application, built from the upstream `@syngrisi/syngrisi` npm package.
- `syngrisi-db`: MongoDB 8.0, reachable only on the internal `syngrisi_data` network.
- `syngrisi_images`: screenshot, baseline and diff storage.
- `syngrisi_backups`: application backup storage.
- `syngrisi_mongodb`: persistent database files.

The Syngrisi UI is served over HTTPS at `https://<SYNGRISI_DOMAIN>` through Caddy. The application and database ports are not published on the host.

## Configure

Set these values in `.env`:

- `SYNGRISI_DOMAIN`: DNS name routed to this host.
- `SYNGRISI_NPM_TAG`: upstream npm release tag. The template pins `3.19.1`; keep it pinned to a tested version for repeatable builds.
- `SYNGRISI_SESSION_STORE_KEY`: long random secret, kept stable between restarts.
- `SYNGRISI_AUTH=true`: keep application authentication enabled.
- `MONGODB_IMAGE`: MongoDB 8.0 image; the database is isolated on an internal network.

Start or rebuild:

```bash
docker compose config --quiet
docker compose build syngrisi
docker compose up -d syngrisi syngrisi-db caddy
docker compose logs -f syngrisi syngrisi-db
```

Complete Syngrisi's first-run setup in the UI. Create a project and API key using its own administration workflow. Do not assume the API key is the demo value shown in development documentation.

## Connect Playwright tests

Install the official SDK in the Playwright test project:

```bash
npm install @syngrisi/playwright-sdk
```

Example fixture usage (provide the API key through your test runner's secret environment):

```ts
import { PlaywrightDriver } from '@syngrisi/playwright-sdk';
import type { Page } from '@playwright/test';

export async function captureVisualCheck(page: Page) {
  const driver = new PlaywrightDriver({
    page,
    url: process.env.SYNGRISI_URL!,
    apiKey: process.env.SYNGRISI_API_KEY!,
    autoAccept: false,
  });

  await driver.startTestSession({
    params: {
      test: 'Smoke visual suite',
      app: 'Application under test',
      run: process.env.CI_RUN_ID ?? 'local',
      branch: process.env.GIT_BRANCH ?? 'main',
      browserName: 'chromium',
      viewport: '1280x800',
    },
  });

  try {
    await page.goto(process.env.BASE_URL!);
    await driver.waitForFonts();
    await driver.check({
      checkName: 'Homepage',
      imageBuffer: await page.screenshot({ fullPage: true }),
      params: { app: 'Application under test', branch: process.env.GIT_BRANCH ?? 'main' },
      collectDom: true,
    });
  } finally {
    await driver.stopTestSession();
  }
}
```

Set `SYNGRISI_URL` to the public HTTPS hostname when tests run outside this Compose network. When a future test-runner service joins the project, it can use `http://syngrisi:3000` internally. Keep `autoAccept: false` so new baselines require review.

## Operational notes

- Back up MongoDB and both Syngrisi volumes before upgrades.
- Keep `SYNGRISI_NPM_TAG` pinned (default `3.19.1`) and pin `MONGODB_IMAGE` to a tested patch/digest in production.
- The upstream Dockerfile installs the package during image build; builds require npm registry access.
- The MongoDB service intentionally has no published host port and no authentication because it is isolated on an internal Docker network. Do not attach untrusted containers to `syngrisi_data`.
- Review upstream Syngrisi release notes before upgrading its app or database.

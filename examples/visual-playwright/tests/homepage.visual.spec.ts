import { test, expect } from '@playwright/test';
import { PlaywrightDriver } from '@syngrisi/playwright-sdk';

test('homepage visual baseline', async ({ page }) => {
  const syngrisiUrl = process.env.SYNGRISI_URL;
  const apiKey = process.env.SYNGRISI_API_KEY;

  if (!syngrisiUrl || !apiKey) {
    throw new Error('Set SYNGRISI_URL and SYNGRISI_API_KEY before running visual tests.');
  }

  const app = process.env.VISUAL_APP ?? 'Example Application';
  const branch = process.env.GIT_BRANCH ?? 'main';
  const driver = new PlaywrightDriver({
    page,
    url: syngrisiUrl,
    apiKey,
    autoAccept: false,
  });

  await driver.startTestSession({
    params: {
      test: 'Homepage visual regression',
      app,
      run: process.env.CI_RUN_ID ?? 'local',
      branch,
      browserName: 'chromium',
      viewport: '1280x800',
    },
  });

  try {
    await page.goto(process.env.BASE_URL ?? 'https://example.com');
    await page.evaluate(() => document.fonts.ready);
    await expect(page).toHaveTitle(/Example Domain/);

    await driver.waitForFonts();
    await driver.check({
      checkName: 'Homepage',
      imageBuffer: await page.screenshot({ fullPage: true }),
      params: { app, branch },
      collectDom: true,
    });
  } finally {
    await driver.stopTestSession();
  }
});

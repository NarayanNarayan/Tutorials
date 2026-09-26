// Visual comparisons. Tagged @visual: skipped by default, run with `npm run test:visual`.
//
// Baselines are per browser *and* per OS (fonts and anti-aliasing differ), so
// login-form-chromium-win32.png will not match on Linux. Generate baselines on the
// platform that runs the check — in CI, inside the official Docker image (section 15):
//
//   npm run test:visual -- --update-snapshots
import { test, expect } from '@playwright/test';
import path from 'node:path';

test.describe('visual', { tag: '@visual' }, () => {
  test('login form', async ({ page }) => {
    await page.goto('/login');
    await expect(page.locator('form')).toHaveScreenshot('login-form.png');
  });

  test('full page, with volatile parts masked', async ({ page }) => {
    await page.clock.setFixedTime(new Date('2030-01-01T00:00:00Z'));  // freeze the clock
    await page.goto('/playground');
    await expect(page).toHaveScreenshot('playground.png', {
      fullPage: true,
      mask: [page.getByTitle('Embedded widget')],                   // paint over it
      maxDiffPixelRatio: 0.01,                                      // tolerate tiny noise
      animations: 'disabled',
    });
  });

  test('stylePath hides elements before capturing', async ({ page }) => {
    await page.goto('/todos');
    await expect(page.getByTestId('todo-list')).toHaveScreenshot('todo-list.png', {
      stylePath: path.join(import.meta.dirname, 'hide-volatile.css'),
    });
  });
});

test('a plain screenshot is just a file, not an assertion', async ({ page }, testInfo) => {
  await page.goto('/');
  const png = await page.screenshot({ path: testInfo.outputPath('home.png') });
  expect(png.byteLength).toBeGreaterThan(1000);
  await testInfo.attach('home', { body: png, contentType: 'image/png' });  // shows in the HTML report
});

// Hooks: beforeEach / afterEach / beforeAll / afterAll, and how they scope.
import { test, expect } from '@playwright/test';

const log: string[] = [];

test.beforeAll(async () => {
  // Once per *worker process*, not once per run. With 4 workers it may run 4 times.
  log.push('beforeAll');
});

test.beforeEach(async ({ page }, testInfo) => {
  log.push(`beforeEach: ${testInfo.title}`);
  await page.goto('/todos');
});

test.afterEach(async ({ page }, testInfo) => {
  // testInfo tells you how the test went — handy for conditional cleanup or logging.
  if (testInfo.status !== testInfo.expectedStatus) {
    console.log(`${testInfo.title} failed on ${page.url()}`);
  }
});

test('hooks run around each test', async ({ page }) => {
  await expect(page.getByRole('heading', { name: 'Todos' })).toBeVisible();
  expect(log).toContain('beforeEach: hooks run around each test');
});

test.describe('nested describe', () => {
  // Outer beforeEach runs first, then this one.
  test.beforeEach(async ({ page }) => {
    await page.getByRole('button', { name: 'Active' }).click();
  });

  test('inherits the outer hooks', async ({ page }) => {
    await expect(page).toHaveURL(/\/todos$/);                    // outer beforeEach
    await expect(page.getByRole('button', { name: 'Active' }))   // inner beforeEach
      .toHaveAttribute('aria-pressed', 'true');
  });
});

test('built-in fixtures', async ({ page, context, browser, browserName, request, baseURL }) => {
  // page     — a tab                          (per test)
  // context  — the isolated browser profile   (per test)
  // browser  — the browser process            (per worker, shared)
  // request  — an API client                  (per test)
  expect(page.context()).toBe(context);
  expect(context.browser()).toBe(browser);
  expect(['chromium', 'firefox', 'webkit']).toContain(browserName);
  expect(baseURL).toMatch(/^http:\/\/localhost:\d+$/);
  expect((await request.get('/api/todos')).status()).toBe(200);
});

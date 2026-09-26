// Organizing tests: tags, annotations, parameterisation, serial mode, per-file config.
import { test, expect } from '@playwright/test';

// ---- tags: filter with --grep @smoke / --grep-invert @slow ------------------------
test('home page loads', { tag: '@smoke' }, async ({ page }) => {
  await page.goto('/');
  await expect(page).toHaveTitle('Acme Tasks');
});

test.describe('todos area', { tag: ['@smoke', '@todos'] }, () => {
  test('todo page loads', async ({ page }) => {
    await page.goto('/todos');
    await expect(page.getByRole('heading', { name: 'Todos' })).toBeVisible();
  });
});

// ---- annotations: skip, fixme, fail, slow ----------------------------------------
test('skipped unconditionally', async () => {
  test.skip(true, 'demonstrates test.skip');
});

test('skipped on one browser', async ({ page, browserName }) => {
  test.skip(browserName === 'webkit', 'feature not supported in WebKit');
  await page.goto('/');
});

test.fixme('known broken — not run at all', async () => {
  // Marked as needing a fix. Playwright does not execute the body.
});

test('expected to fail', async ({ page }) => {
  // test.fail inverts the result: this test *passes* only if the body fails.
  // Use it to document a known bug; it alerts you the day the bug gets fixed.
  test.fail(true, 'Clear completed has no confirmation yet');
  await page.goto('/todos');
  await page.getByRole('button', { name: 'Clear completed' }).click();
  await expect(page.getByRole('dialog')).toBeVisible({ timeout: 500 });
});

test('slow test gets triple the timeout', async ({ page }) => {
  test.slow();
  await page.goto('/playground');
});

test('custom annotations appear in the report', async ({ page }) => {
  test.info().annotations.push({ type: 'issue', description: 'https://example.com/issues/42' });
  await page.goto('/');
});

// ---- parameterised tests: generate one test per case ------------------------------
const logins = [
  { user: 'demo', password: 'secret', ok: true },
  { user: 'demo', password: 'wrong', ok: false },
  { user: 'nobody', password: 'secret', ok: false },
];

for (const { user, password, ok } of logins) {
  // Titles must be unique, so put the parameters in them.
  test(`login ${user}/${password} → ${ok ? 'success' : 'rejected'}`, async ({ request }) => {
    const res = await request.post('/api/login', { data: { username: user, password } });
    expect(res.ok()).toBe(ok);
  });
}

// ---- per-describe configuration ----------------------------------------------------
test.describe('configured block', () => {
  test.use({ viewport: { width: 600, height: 400 }, locale: 'en-GB' });
  test.describe.configure({ retries: 1, timeout: 20_000 });

  test('uses the overrides', async ({ page, viewport }) => {
    expect(viewport).toEqual({ width: 600, height: 400 });
    await page.goto('/playground');
    await expect(page.getByTestId('locale')).toContainText('en-GB');
  });
});

// ---- serial mode: when tests genuinely depend on each other ------------------------
test.describe('serial: a single session walked through in steps', () => {
  // Tests run in order in one worker; if one fails, the rest are skipped.
  // Prefer independent tests — reach for this only when setup is truly expensive.
  test.describe.configure({ mode: 'serial' });

  let page: import('@playwright/test').Page;
  test.beforeAll(async ({ browser }) => { page = await browser.newPage(); });
  test.afterAll(async () => { await page.close(); });

  test('step 1: add', async () => {
    await page.goto('/todos');
    await page.getByLabel('New todo').fill('Serial todo');
    await page.getByLabel('New todo').press('Enter');
    await expect(page.getByText('Serial todo')).toBeVisible();
  });

  test('step 2: still there', async () => {
    await page.reload();
    await expect(page.getByText('Serial todo')).toBeVisible();
  });
});

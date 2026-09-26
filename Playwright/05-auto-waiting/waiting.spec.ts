// Auto-waiting: why Playwright tests need (almost) no explicit waits.
import { test, expect } from '@playwright/test';

test.beforeEach(async ({ page }) => {
  await page.goto('/playground');
});

test('actions wait for their target to be actionable', async ({ page }) => {
  // #late-button is display:none for 2s after load. `click` waits until it is
  // attached, visible, stable, enabled and receiving events — then clicks.
  await page.getByRole('button', { name: 'I appear late' }).click();
});

test('actions wait for enabled', async ({ page }) => {
  const submit = page.getByRole('button', { name: 'Submit' });

  // Enable the button 500 ms from now, from inside the page.
  await page.evaluate(() => setTimeout(() => {
    (document.getElementById('terms') as HTMLInputElement).click();
  }, 500));

  await submit.click();                                   // waits for the disabled -> enabled flip
  await expect(page.locator('#form-result')).toContainText('Submitted');
});

test('assertions wait for the page to catch up', async ({ page }) => {
  await page.getByRole('button', { name: 'Load data' }).click();
  // The API takes 1.5s. No sleep, no waitFor — the assertion retries.
  await expect(page.locator('#data-result')).toHaveText('Loaded after 1500 ms');
});

test('trial: check actionability without acting', async ({ page }) => {
  const submit = page.getByRole('button', { name: 'Submit' });
  const err = await submit.click({ trial: true, timeout: 500 }).catch(e => e);
  expect(err.message).toContain('element is not enabled');
});

test('bypassing the checks — almost always the wrong fix', async ({ page }) => {
  // dispatchEvent fires a click on a still-hidden element. It "passes", but no real
  // user could do this — the test now proves nothing. `click({ force: true })` skips
  // some of the same checks and hides real bugs the same way.
  await page.locator('#late-button').dispatchEvent('click');
});

test.describe('when you do need an explicit wait', () => {
  test('wait for a network response', async ({ page }) => {
    // Register the wait *before* the action that triggers the request.
    const responsePromise = page.waitForResponse(r => r.url().includes('/api/slow') && r.ok());
    await page.getByRole('button', { name: 'Load data' }).click();
    const response = await responsePromise;
    expect(await response.json()).toEqual({ message: 'Loaded after 1500 ms' });
  });

  test('wait for a URL after navigation', async ({ page }) => {
    await page.getByRole('link', { name: 'Todos' }).first().click();
    await page.waitForURL('**/todos');
  });

  test('wait for a locator state', async ({ page }) => {
    // Useful when you need the element but are not asserting on it.
    await page.locator('#late-button').waitFor({ state: 'visible' });
  });

  test('wait for a load state', async ({ page }) => {
    await page.goto('/todos', { waitUntil: 'domcontentloaded' });
    await page.waitForLoadState('load');
  });
});

test('never: page.waitForTimeout', async ({ page }) => {
  // A fixed sleep is either too short (flaky) or too long (slow) — usually both,
  // on different machines. It exists for debugging only.
  //
  //   await page.getByRole('button', { name: 'Load data' }).click();
  //   await page.waitForTimeout(2000);                                  // don't
  //   expect(await page.locator('#data-result').textContent()).toBe(...);
  //
  // Replace it with a web-first assertion on the thing you were waiting for.
  await page.getByRole('button', { name: 'Load data' }).click();
  await expect(page.locator('#data-result')).toHaveText(/Loaded/);
});

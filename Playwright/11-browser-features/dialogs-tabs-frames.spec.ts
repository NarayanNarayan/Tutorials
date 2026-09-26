// Dialogs, new tabs, iframes and running code inside the page.
import { test, expect } from '@playwright/test';

test.beforeEach(async ({ page }) => {
  await page.goto('/playground');
});

test.describe('dialogs', () => {
  test('alerts are auto-dismissed by default', async ({ page }) => {
    // With no 'dialog' listener, Playwright dismisses every dialog for you.
    await page.getByRole('button', { name: 'Alert' }).click();
    await expect(page.locator('#dialog-result')).toHaveText('Alert dismissed');
  });

  test('dismissing a confirm returns false', async ({ page }) => {
    await page.getByRole('button', { name: 'Delete account' }).click();
    await expect(page.locator('#dialog-result')).toHaveText('Deletion cancelled');
  });

  test('accept a confirm, and read its message', async ({ page }) => {
    // Register the handler before the click. `once` so it does not leak into later steps.
    page.once('dialog', async dialog => {
      expect(dialog.type()).toBe('confirm');
      expect(dialog.message()).toBe('Really delete your account?');
      await dialog.accept();
    });
    await page.getByRole('button', { name: 'Delete account' }).click();
    await expect(page.locator('#dialog-result')).toHaveText('Account deleted');
  });

  test('answer a prompt', async ({ page }) => {
    page.once('dialog', dialog => {
      expect(dialog.defaultValue()).toBe('untitled');
      return dialog.accept('My project');
    });
    await page.getByRole('button', { name: 'Rename' }).click();
    await expect(page.locator('#dialog-result')).toHaveText('Renamed to My project');
  });
});

test.describe('tabs and popups', () => {
  test('a link that opens a new tab', async ({ page, context }) => {
    const pagePromise = context.waitForEvent('page');       // start waiting first
    await page.getByRole('link', { name: 'Open todos in a new tab' }).click();
    const newTab = await pagePromise;

    await newTab.waitForLoadState();
    await expect(newTab).toHaveURL('/todos');
    await expect(newTab.getByRole('heading', { name: 'Todos' })).toBeVisible();
    expect(context.pages()).toHaveLength(2);

    await newTab.close();
    await expect(page.getByRole('heading', { name: 'Playground' })).toBeVisible();
  });

  test('page.waitForEvent("popup") is the per-page equivalent', async ({ page }) => {
    const popupPromise = page.waitForEvent('popup');
    await page.getByRole('link', { name: 'Open todos in a new tab' }).click();
    const popup = await popupPromise;
    await expect(popup).toHaveTitle('Todos · Acme Tasks');
  });
});

test.describe('iframes', () => {
  test('frameLocator reaches inside an iframe', async ({ page }) => {
    const frame = page.frameLocator('iframe[title="Embedded widget"]');
    await frame.getByLabel('Coupon').fill('SAVE10');
    await frame.getByRole('button', { name: 'Apply' }).click();
    await expect(frame.getByText('10% off applied')).toBeVisible();
  });

  test('or go through a locator with contentFrame()', async ({ page }) => {
    const frame = page.getByTitle('Embedded widget').contentFrame();
    await frame.getByLabel('Coupon').fill('WRONG');
    await frame.getByRole('button', { name: 'Apply' }).click();
    await expect(frame.getByText('Invalid coupon')).toBeVisible();
  });
});

test.describe('running JavaScript in the page', () => {
  test('evaluate returns serialisable values', async ({ page }) => {
    const title = await page.evaluate(() => document.title);
    expect(title).toBe('Playground · Acme Tasks');

    // Pass arguments explicitly — the function runs in the browser, not in Node,
    // so it cannot see your test's local variables.
    const sum = await page.evaluate(([a, b]) => a + b, [2, 3]);
    expect(sum).toBe(5);
  });

  test('locator.evaluate works on one element', async ({ page }) => {
    const tag = await page.getByLabel('Country').evaluate(el => el.tagName);
    expect(tag).toBe('SELECT');
  });

  test('addInitScript runs before any page script', async ({ page }) => {
    // Useful for stubbing globals, feature flags, or Math.random.
    await page.addInitScript(() => { (window as any).FEATURE_FLAGS = { newUi: true }; });
    await page.goto('/playground');
    expect(await page.evaluate(() => (window as any).FEATURE_FLAGS)).toEqual({ newUi: true });
  });

  test('exposeFunction lets the page call back into Node', async ({ page }) => {
    const calls: string[] = [];
    await page.exposeFunction('reportToTest', (msg: string) => { calls.push(msg); });
    await page.evaluate(() => (window as any).reportToTest('hello from the browser'));
    expect(calls).toEqual(['hello from the browser']);
  });
});

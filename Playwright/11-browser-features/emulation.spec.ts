// Emulation: devices, viewport, locale, timezone, color scheme, geolocation, offline, time.
import { test, expect, devices } from '@playwright/test';

test.describe('mobile device', () => {
  // A device descriptor sets viewport, user agent, touch, and device scale factor.
  // `defaultBrowserType` is dropped so this also works inside Firefox/WebKit projects.
  const { defaultBrowserType: _, ...pixel } = devices['Pixel 7'];
  test.use(pixel);

  test('renders at phone size', async ({ page, isMobile, hasTouch }) => {
    await page.goto('/playground');
    await expect(page.getByTestId('viewport')).toHaveText('Viewport: 412x839');
    expect(hasTouch).toBe(true);
    expect(typeof isMobile).toBe('boolean');     // true in Chromium; Firefox has no mobile mode
  });
});

test.describe('viewport', () => {
  test.use({ viewport: { width: 800, height: 600 } });

  test('fixed size, and resizing mid-test', async ({ page }) => {
    await page.goto('/playground');
    await expect(page.getByTestId('viewport')).toHaveText('Viewport: 800x600');
    await page.setViewportSize({ width: 1024, height: 700 });
    await expect(page.getByTestId('viewport')).toHaveText('Viewport: 1024x700');
  });
});

test.describe('locale', () => {
  test.use({ locale: 'de-DE' });

  test('number formatting follows the locale', async ({ page }) => {
    await page.goto('/playground');
    await expect(page.getByTestId('locale')).toHaveText('Locale: de-DE, 1.234.567,89');
  });
});

test.describe('color scheme', () => {
  test.use({ colorScheme: 'dark' });

  test('prefers-color-scheme: dark', async ({ page }) => {
    await page.goto('/playground');
    await expect(page.getByTestId('color-scheme')).toHaveText('Scheme: dark');

    await page.emulateMedia({ colorScheme: 'light' });      // switch mid-test
    await page.reload();
    await expect(page.getByTestId('color-scheme')).toHaveText('Scheme: light');
  });
});

test.describe('geolocation', () => {
  test.use({ geolocation: { latitude: 12.9716, longitude: 77.5946 }, permissions: ['geolocation'] });

  test('reports the emulated position', async ({ page }) => {
    await page.goto('/playground');
    await page.getByRole('button', { name: 'Where am I?' }).click();
    await expect(page.getByTestId('position')).toHaveText('Lat 12.9716, Lon 77.5946');
  });
});

test('offline mode', async ({ page, context }) => {
  await page.goto('/todos');
  await context.setOffline(true);
  await page.getByLabel('New todo').fill('Offline todo');
  await page.getByLabel('New todo').press('Enter');
  await expect(page.getByRole('alert')).toContainText('Something went wrong');
  await context.setOffline(false);
});

test.describe('controlling time with page.clock', () => {
  test('freeze the clock at a fixed moment', async ({ page }) => {
    await page.clock.setFixedTime(new Date('2030-01-01T09:30:00Z'));
    await page.goto('/playground');
    await expect(page.locator('#clock')).toHaveText('2030-01-01 09:30:00');
  });

  test('fast-forward timers instead of waiting for them', async ({ page }) => {
    await page.clock.install({ time: new Date('2030-01-01T00:00:00Z') });
    await page.goto('/playground');

    // The late button needs 2s of page time; skip it instantly.
    await expect(page.locator('#late-button')).toBeHidden();
    await page.clock.fastForward(2000);
    await expect(page.getByRole('button', { name: 'I appear late' })).toBeVisible();

    // The toast hides itself after 3s.
    await page.getByRole('button', { name: 'Show toast' }).click();
    await expect(page.locator('#toast')).toBeVisible();
    await page.clock.fastForward('00:03');
    await expect(page.locator('#toast')).toBeHidden();
  });

  test('pause and step through time', async ({ page }) => {
    await page.clock.install({ time: new Date('2030-01-01T00:00:00Z') });
    await page.goto('/playground');
    await page.clock.pauseAt(new Date('2030-01-01T12:00:00Z'));
    await expect(page.locator('#clock')).toHaveText('2030-01-01 12:00:00');

    await page.clock.runFor(5000);                          // fires the 1s interval 5 times
    await expect(page.locator('#clock')).toHaveText('2030-01-01 12:00:05');
  });
});

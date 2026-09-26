import { test, expect, type Page } from '@playwright/test';
import { USER_STATE } from './paths';

test.describe('signed in via saved storage state', () => {
  // Every test in this block starts already logged in — no login UI at all.
  // (Set `use.storageState` in a project to apply it to a whole project.)
  test.use({ storageState: USER_STATE });

  test('dashboard is accessible', async ({ page }) => {
    await page.goto('/dashboard');
    await expect(page.getByText('Welcome back, demo!')).toBeVisible();
  });

  test('the API sees the same session', async ({ page }) => {
    const me = await page.request.get('/api/me');
    expect(await me.json()).toEqual({ user: 'demo' });
  });
});

test.describe('signed out', () => {
  test('dashboard redirects to login', async ({ page }) => {
    await page.goto('/dashboard');
    await expect(page).toHaveURL('/login?next=/dashboard');
  });

  test('logging in via the API is faster than via the UI', async ({ page }) => {
    // page.request shares cookies with the page, so this logs the *page* in.
    await page.request.post('/api/login', { data: { username: 'demo', password: 'secret' } });
    await page.goto('/dashboard');
    await expect(page.getByText('Welcome back, demo!')).toBeVisible();
  });
});

test('signing out ends the session', async ({ page }) => {
  // Do NOT use the saved USER_STATE here. The file holds a copy of the cookie, but the
  // session it points to lives on the server — signing out would invalidate it for
  // every other test using USER_STATE, in parallel, right now. Tests that mutate a
  // session need a session of their own.
  await page.request.post('/api/login', { data: { username: 'demo', password: 'secret' } });

  await page.goto('/dashboard');
  await page.getByRole('button', { name: 'Sign out' }).click();
  await expect(page).toHaveURL('/login');

  await page.goto('/dashboard');
  await expect(page).toHaveURL(/\/login/);
});

test('two users at once, in two contexts', async ({ browser }) => {
  const login = async (user: string, password: string): Promise<Page> => {
    const context = await browser.newContext();
    const page = await context.newPage();
    await page.request.post('/api/login', { data: { username: user, password } });
    await page.goto('/dashboard');
    return page;
  };

  const demo = await login('demo', 'secret');
  const admin = await login('admin', 'admin123');

  await expect(demo.getByText('Welcome back, demo!')).toBeVisible();
  await expect(admin.getByText('Welcome back, admin!')).toBeVisible();

  await demo.context().close();
  await admin.context().close();
});

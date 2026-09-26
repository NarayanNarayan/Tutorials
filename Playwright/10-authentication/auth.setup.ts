// Runs once, before the browser projects (see `dependencies` in playwright.config.ts).
// Logs in through the real UI and saves cookies + localStorage to a file that
// other tests load with `test.use({ storageState })`.
import { test as setup, expect } from '@playwright/test';
import { USER_STATE } from './paths';

setup('authenticate as demo', async ({ page }) => {
  await page.goto('/login');
  await page.getByLabel('Username').fill('demo');
  await page.getByLabel('Password').fill('secret');
  await page.getByRole('button', { name: 'Sign in' }).click();

  // Wait until login has *finished* — otherwise you may save a half-set session.
  await expect(page.getByText('Welcome back, demo!')).toBeVisible();

  await page.context().storageState({ path: USER_STATE });
});

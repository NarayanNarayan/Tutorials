// Run this first. If it passes, Node, Playwright, the browsers and the
// sample app are all working:   npx playwright test 00-setup
import { test, expect } from '@playwright/test';

test('the sample app is reachable', async ({ page }) => {
  await page.goto('/');
  await expect(page).toHaveTitle('Acme Tasks');
  await expect(page.getByRole('heading', { name: 'Welcome to Acme Tasks' })).toBeVisible();
});

test('the API answers', async ({ request }) => {
  const res = await request.get('/api/todos');
  expect(res.ok()).toBe(true);
  expect(await res.json()).toHaveLength(2);
});

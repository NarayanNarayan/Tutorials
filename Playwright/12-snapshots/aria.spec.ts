// ARIA snapshots: assert on the accessibility tree as YAML.
// Unlike screenshots, they are identical on every OS and browser — safe to run everywhere.
import { test, expect } from '@playwright/test';

test('the login form, as a screen reader sees it', async ({ page }) => {
  await page.goto('/login');
  await expect(page.locator('form')).toMatchAriaSnapshot(`
    - text: Username
    - textbox "Username"
    - text: Password
    - textbox "Password"
    - paragraph:
      - checkbox "Remember me"
      - text: Remember me
    - button "Sign in"
    - alert
  `);
});

test('partial matching: list only what you care about', async ({ page }) => {
  await page.goto('/todos');
  // Children not mentioned are ignored; regex values are allowed.
  await expect(page.getByTestId('todo-list')).toMatchAriaSnapshot(`
    - list "Todo items":
      - listitem:
        - checkbox "Toggle Read the Playwright docs" [checked]
      - listitem:
        - checkbox "Toggle Write a first test"
        - button /Delete/
  `);
});

test('snapshot stored in a file', async ({ page }) => {
  await page.goto('/');
  // First run with --update-snapshots writes 12-snapshots/aria.spec.ts-snapshots/home-nav.aria.yml.
  await expect(page.getByRole('navigation', { name: 'Main' })).toMatchAriaSnapshot({ name: 'home-nav.aria.yml' });
});

test('generate a snapshot to paste into a test', async ({ page }) => {
  await page.goto('/playground');
  const yaml = await page.getByRole('group', { name: 'Plan' }).ariaSnapshot();
  expect(yaml).toContain('- radio "Free" [checked]');
});

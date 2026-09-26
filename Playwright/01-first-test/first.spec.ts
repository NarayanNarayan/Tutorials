// The anatomy of a Playwright test.
import { test, expect } from '@playwright/test';

// `test(title, fn)` — fn receives *fixtures*. `page` is a fresh tab in a fresh,
// isolated browser context: no cookies, no storage, nothing shared with other tests.
test('home page links to the todo list', async ({ page }) => {
  // 1. Arrange — go somewhere. Relative URLs resolve against `baseURL` in the config.
  await page.goto('/');

  // 2. Act — find an element the way a user would, then interact.
  await page.getByRole('link', { name: 'Manage your todos' }).click();

  // 3. Assert — web-first assertions retry until they pass or time out.
  await expect(page).toHaveURL('/todos');
  await expect(page.getByRole('heading', { level: 1 })).toHaveText('Todos');
});

test('adding a todo shows it in the list', async ({ page }) => {
  await page.goto('/todos');

  await page.getByPlaceholder('What needs to be done?').fill('Buy milk');
  await page.getByRole('button', { name: 'Add' }).click();

  // toContainText with an array: one entry per element, in order, each a substring.
  // (toHaveText would fail here — each <li> also contains its "Delete" button text.)
  await expect(page.getByTestId('todo-list').getByRole('listitem')).toContainText([
    'Read the Playwright docs',
    'Write a first test',
    'Buy milk',
  ]);
  await expect(page.getByTestId('todo-count')).toHaveText('2 items left');
});

// Every test gets its own context, so the todo added above is *not* here.
test('tests are isolated from each other', async ({ page }) => {
  await page.goto('/todos');
  await expect(page.getByTestId('todo-list').getByRole('listitem')).toHaveCount(2);
});

// Group related tests; `describe` titles prefix the test titles in reports.
test.describe('navigation', () => {
  test('header marks the current page', async ({ page }) => {
    await page.goto('/playground');
    const nav = page.getByRole('navigation', { name: 'Main' });
    await expect(nav.getByRole('link', { name: 'Playground' })).toHaveAttribute('aria-current', 'page');
  });
});

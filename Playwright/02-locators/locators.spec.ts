// Locators: how to find elements, in order of preference.
import { test, expect } from '@playwright/test';

test.beforeEach(async ({ page }) => {
  await page.goto('/playground');
});

test('getByRole — the first choice', async ({ page }) => {
  // Role + accessible name is how assistive technology sees the page,
  // and it survives CSS and markup refactors.
  await expect(page.getByRole('heading', { name: 'Form controls' })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Load data' })).toBeEnabled();
  await expect(page.getByRole('checkbox', { name: 'I accept the terms' })).not.toBeChecked();
  await expect(page.getByRole('radio', { name: 'Free' })).toBeChecked();
  await expect(page.getByRole('combobox', { name: 'Country' })).toHaveValue('');

  // Name matching is a case-insensitive substring by default; `exact` turns that off.
  // 'load' matches both "Load data" and "Download report".
  await expect(page.getByRole('button', { name: 'load' })).toHaveCount(2);
  await expect(page.getByRole('button', { name: 'load', exact: true })).toHaveCount(0);
  await expect(page.getByRole('button', { name: 'Load data', exact: true })).toHaveCount(1);
});

test('getByLabel, getByPlaceholder, getByText', async ({ page }) => {
  await page.getByLabel('Full name').fill('Ada');
  await expect(page.getByPlaceholder('Jane Doe')).toHaveValue('Ada');

  await expect(page.getByText('One of every awkward widget')).toBeVisible();
  // A regex gives you full control over the match.
  await expect(page.getByText(/^Current time:/)).toBeVisible();
});

test('getByTestId — when there is nothing user-visible to hold on to', async ({ page }) => {
  // Reads `data-testid` (configurable via `use.testIdAttribute`).
  await expect(page.getByTestId('viewport')).toContainText('Viewport:');
});

test('getByTitle', async ({ page }) => {
  await expect(page.getByTitle('Embedded widget')).toBeVisible();   // the <iframe title>
});

test('chaining narrows the search', async ({ page }) => {
  const table = page.getByRole('table');
  await expect(table.getByRole('row')).toHaveCount(4);              // header + 3

  // filter({ hasText }) keeps elements that contain the text somewhere inside.
  const bobRow = table.getByRole('row').filter({ hasText: 'Bob' });
  await bobRow.getByRole('button', { name: 'Edit' }).click();
  await expect(page.locator('#table-result')).toHaveText('Editing Bob');
});

test('filter by a child locator, and by its absence', async ({ page }) => {
  const rows = page.getByRole('row');
  // Rows that contain an Admin cell ...
  await expect(rows.filter({ has: page.getByRole('cell', { name: 'Admin' }) })).toHaveCount(1);
  // ... and rows that contain no button (just the header row).
  await expect(rows.filter({ hasNot: page.getByRole('button') })).toHaveCount(1);
});

test('first, last, nth — use sparingly', async ({ page }) => {
  const editButtons = page.getByRole('button', { name: 'Edit' });
  await expect(editButtons).toHaveCount(3);
  await editButtons.nth(2).click();                                 // zero-based
  await expect(page.locator('#table-result')).toHaveText('Editing Carol');
});

test('or / and combine locators', async ({ page }) => {
  // or: whichever of two things is present.
  const either = page.getByRole('button', { name: 'Alert' }).or(page.getByRole('button', { name: 'Nope' }));
  await expect(either).toBeVisible();

  // and: both conditions must hold for the same element.
  const exact = page.getByRole('button').and(page.getByText('Double-click me'));
  await expect(exact).toHaveCount(1);
});

test('CSS and XPath still work, as a last resort', async ({ page }) => {
  await expect(page.locator('#country option')).toHaveCount(4);
  await expect(page.locator('xpath=//legend')).toHaveText('Plan');
});

test('locators pierce open shadow DOM automatically', async ({ page }) => {
  const card = page.locator('user-card');
  await card.getByRole('button', { name: 'Follow' }).click();
  await expect(card.getByText('Following')).toBeVisible();
});

test('strictness: an action on an ambiguous locator fails loudly', async ({ page }) => {
  // Three "Edit" buttons — Playwright refuses to guess which one you meant.
  const error = await page.getByRole('button', { name: 'Edit' }).click({ timeout: 1000 }).catch(e => e);
  expect(error.message).toContain('strict mode violation');
});

test('locators are lazy: they are re-resolved on every use', async ({ page }) => {
  await page.goto('/todos');
  const items = page.getByTestId('todo-list').getByRole('listitem'); // nothing queried yet
  await expect(items).toHaveCount(2);

  await page.getByLabel('New todo').fill('Third');
  await page.getByLabel('New todo').press('Enter');

  await expect(items).toHaveCount(3);                               // same locator, fresh result
});

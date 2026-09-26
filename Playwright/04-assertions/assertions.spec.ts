// Assertions: web-first (retrying) vs. generic (instant).
import { test, expect } from '@playwright/test';

test.describe('web-first assertions — they retry', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/playground');
  });

  test('visibility and state', async ({ page }) => {
    await expect(page.getByRole('heading', { name: 'Playground' })).toBeVisible();
    await expect(page.locator('#toast')).toBeHidden();
    await expect(page.getByRole('button', { name: 'Submit' })).toBeDisabled();
    await expect(page.getByLabel('Full name')).toBeEditable();
    await expect(page.getByLabel('Full name')).toBeEmpty();
    await expect(page.getByRole('radio', { name: 'Free' })).toBeChecked();
    await expect(page.locator('#does-not-exist')).not.toBeAttached();
  });

  test('text: exact, substring, regex, arrays', async ({ page }) => {
    const legend = page.locator('legend');
    await expect(legend).toHaveText('Plan');                  // full text (whitespace-normalised)
    await expect(legend).toContainText('Pla');                // substring
    await expect(page.locator('#clock')).toHaveText(/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}$/);

    // An array asserts on every matched element, in order.
    await expect(page.getByRole('row').filter({ has: page.getByRole('cell') }).locator('td:first-child'))
      .toHaveText(['Alice', 'Bob', 'Carol']);
  });

  test('values, attributes, classes, CSS, count', async ({ page }) => {
    await page.getByLabel('Country').selectOption('us');
    await expect(page.getByLabel('Country')).toHaveValue('us');
    await expect(page.getByLabel('Full name')).toHaveAttribute('placeholder', 'Jane Doe');
    await expect(page.getByLabel('Full name')).toHaveId('full-name');
    await expect(page.locator('#late-button')).toHaveClass(/hidden/);
    await expect(page.locator('#toast')).toHaveCSS('display', 'none');
    await expect(page.locator('#country option')).toHaveCount(4);
  });

  test('accessibility-oriented assertions', async ({ page }) => {
    await expect(page.getByRole('checkbox', { name: 'I accept the terms' }))
      .toHaveAccessibleName('I accept the terms');
    await expect(page.locator('#hover-target')).toHaveRole('button');
  });

  test('page-level: title and URL', async ({ page }) => {
    await expect(page).toHaveTitle(/Playground/);
    await expect(page).toHaveURL(/\/playground$/);
  });
});

test.describe('generic assertions — they do not retry', () => {
  test('plain values', async ({ request }) => {
    const todos = await (await request.get('/api/todos')).json();

    expect(todos).toHaveLength(2);
    expect(todos[0]).toEqual({ id: 1, title: 'Read the Playwright docs', done: true });
    expect(todos[0]).toMatchObject({ done: true });            // subset match
    expect(todos.map((t: { title: string }) => t.title)).toContain('Write a first test');
    expect(todos[1].id).toBeGreaterThan(todos[0].id);
    expect(todos).toEqual(expect.arrayContaining([expect.objectContaining({ id: 2 })]));
  });

  test('the trap: a generic assertion on page state does not wait', async ({ page }) => {
    await page.goto('/playground');
    await page.getByRole('button', { name: 'Load data' }).click();

    // WRONG — reads the text once, immediately, while it still says "Loading…":
    const text = await page.locator('#data-result').textContent();
    expect(text).toBe('Loading…');

    // RIGHT — retries until the slow request finishes:
    await expect(page.locator('#data-result')).toHaveText('Loaded after 1500 ms');
  });
});

test.describe('assertion modifiers', () => {
  test('custom timeout and message', async ({ page }) => {
    await page.goto('/playground');
    await expect(page.getByRole('button', { name: 'I appear late' }), 'the late button should show up')
      .toBeVisible({ timeout: 10_000 });
  });

  test('soft assertions keep going and report everything at the end', async ({ page }) => {
    await page.goto('/playground');
    await expect.soft(page.getByLabel('Full name')).toBeEmpty();
    await expect.soft(page.getByLabel('Country')).toHaveValue('');
    await expect.soft(page.getByRole('radio', { name: 'Free' })).toBeChecked();
    // A soft failure marks the test failed but does not stop it. To stop early:
    expect(test.info().errors).toHaveLength(0);
  });

  test('expect.poll retries any async function', async ({ request }) => {
    // Poll the API until a condition holds — useful for eventually-consistent backends.
    await request.post('/api/todos', { data: { title: 'Polled' } });
    await expect.poll(async () => {
      const res = await request.get('/api/todos');
      return (await res.json()).length;
    }, { intervals: [100, 250, 500], timeout: 5_000 }).toBe(3);
  });

  test('toPass retries a whole block', async ({ page }) => {
    await page.goto('/playground');
    await expect(async () => {
      await page.getByRole('button', { name: 'Show toast' }).click();
      await expect(page.getByRole('status').filter({ hasText: 'Saved!' })).toBeVisible({ timeout: 500 });
    }).toPass({ timeout: 5_000 });
  });
});

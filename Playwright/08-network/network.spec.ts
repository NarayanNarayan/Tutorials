// Network: observe, mock, modify and block HTTP traffic.
import { test, expect } from '@playwright/test';
import path from 'node:path';

test.describe('mocking with page.route', () => {
  test('replace an API response entirely', async ({ page }) => {
    // Routes must be registered before the page makes the request.
    await page.route('**/api/todos', route => route.fulfill({
      json: [
        { id: 100, title: 'Mocked todo', done: false },
        { id: 101, title: 'Another mock', done: true },
      ],
    }));

    await page.goto('/todos');
    await expect(page.getByTestId('todo-list').getByRole('listitem')).toContainText(['Mocked todo', 'Another mock']);
  });

  test('simulate a server error', async ({ page }) => {
    await page.route('**/api/todos', route =>
      route.request().method() === 'POST'
        ? route.fulfill({ status: 500, json: { error: 'Database on fire' } })
        : route.continue());

    await page.goto('/todos');
    await page.getByLabel('New todo').fill('Will fail');
    await page.getByLabel('New todo').press('Enter');
    await expect(page.getByRole('alert')).toHaveText('Something went wrong: Database on fire');
  });

  test('simulate an empty state', async ({ page }) => {
    await page.route('**/api/todos', route => route.fulfill({ json: [] }));
    await page.goto('/todos');
    await expect(page.getByTestId('todo-count')).toHaveText('0 items left');
  });

  test('modify a real response', async ({ page }) => {
    await page.route('**/api/todos', async route => {
      const response = await route.fetch();                       // hit the real server
      const todos = await response.json();
      todos.push({ id: 999, title: 'Injected by the test', done: false });
      await route.fulfill({ response, json: todos });             // keep status + headers
    });

    await page.goto('/todos');
    await expect(page.getByTestId('todo-list').getByRole('listitem')).toHaveCount(3);
    await expect(page.getByText('Injected by the test')).toBeVisible();
  });

  test('modify a request before it is sent', async ({ page }) => {
    await page.route('**/api/todos', route => {
      if (route.request().method() !== 'POST') return route.continue();
      const data = route.request().postDataJSON();
      return route.continue({ postData: JSON.stringify({ title: data.title.toUpperCase() }) });
    });

    await page.goto('/todos');
    await page.getByLabel('New todo').fill('shout');
    await page.getByLabel('New todo').press('Enter');
    await expect(page.getByText('SHOUT')).toBeVisible();
  });

  test('simulate a slow network', async ({ page }) => {
    await page.route('**/api/todos', async route => {
      await new Promise(r => setTimeout(r, 1000));
      await route.continue();
    });
    await page.goto('/todos');
    await expect(page.getByText('Loading todos…')).toBeVisible();   // the loading state is now testable
    await expect(page.getByText('Loading todos…')).toBeHidden();
  });

  test('abort requests — e.g. block images, fonts, analytics', async ({ page }) => {
    await page.route('**/*.css', route => route.abort());
    await page.goto('/');
    // Without the stylesheet the header falls back to the browser default background.
    await expect(page.locator('header')).toHaveCSS('background-color', 'rgba(0, 0, 0, 0)');
  });

  test('context.route applies to every page in the context', async ({ context, page }) => {
    await context.route('**/api/slow**', route => route.fulfill({ json: { message: 'Instant!' } }));
    await page.goto('/playground');
    await page.getByRole('button', { name: 'Load data' }).click();
    await expect(page.locator('#data-result')).toHaveText('Instant!');
  });
});

test.describe('observing traffic', () => {
  test('wait for and inspect a specific request', async ({ page }) => {
    await page.goto('/todos');

    const requestPromise = page.waitForRequest(r => r.url().endsWith('/api/todos') && r.method() === 'POST');
    await page.getByLabel('New todo').fill('Observed');
    await page.getByLabel('New todo').press('Enter');
    const request = await requestPromise;

    expect(request.postDataJSON()).toEqual({ title: 'Observed' });
    const response = await request.response();
    expect(response?.status()).toBe(201);
  });

  test('listen to every request', async ({ page }) => {
    const apiCalls: string[] = [];
    page.on('request', r => {
      if (r.url().includes('/api/')) apiCalls.push(`${r.method()} ${new URL(r.url()).pathname}`);
    });

    await page.goto('/todos');
    await page.getByRole('checkbox', { name: 'Toggle Write a first test' }).check();
    await expect(page.getByTestId('todo-count')).toHaveText('0 items left');

    expect(apiCalls).toEqual(['GET /api/todos', 'PATCH /api/todos/2']);
  });

  test('catch console errors and uncaught exceptions', async ({ page }) => {
    const errors: string[] = [];
    page.on('console', msg => { if (msg.type() === 'error') errors.push(msg.text()); });
    page.on('pageerror', err => errors.push(err.message));

    await page.goto('/todos');
    await page.evaluate(() => console.error('boom'));
    expect(errors).toEqual(['boom']);
  });
});

test.describe('HAR files', () => {
  test('replay recorded traffic', async ({ page }) => {
    // Record once with:   routeFromHAR(path, { update: true })  against the real server,
    // commit the .har, then replay it — no backend required.
    await page.routeFromHAR(path.join(import.meta.dirname, 'todos.har'), {
      url: '**/api/todos',
    });
    await page.goto('/todos');
    await expect(page.getByText('Recorded in a HAR file')).toBeVisible();
  });
});

// API testing with the `request` fixture — no browser involved.
import { test, expect } from '@playwright/test';

test.describe('todos API', () => {
  test('GET returns the seed data', async ({ request }) => {
    const res = await request.get('/api/todos');

    expect(res.status()).toBe(200);
    expect(res.headers()['content-type']).toBe('application/json');
    await expect(res).toBeOK();                             // 2xx
    expect(await res.json()).toEqual([
      { id: 1, title: 'Read the Playwright docs', done: true },
      { id: 2, title: 'Write a first test', done: false },
    ]);
  });

  test('full CRUD round-trip', async ({ request }) => {
    // Create
    const created = await request.post('/api/todos', { data: { title: 'API todo' } });
    expect(created.status()).toBe(201);
    const todo = await created.json();
    expect(todo).toEqual({ id: expect.any(Number), title: 'API todo', done: false });

    // Update
    const patched = await request.patch(`/api/todos/${todo.id}`, { data: { done: true } });
    expect(await patched.json()).toMatchObject({ id: todo.id, done: true });

    // Delete
    const deleted = await request.delete(`/api/todos/${todo.id}`);
    expect(deleted.status()).toBe(204);

    // Gone
    expect((await request.get(`/api/todos/${todo.id}`)).status()).toBe(404);
  });

  test('validation errors', async ({ request }) => {
    const res = await request.post('/api/todos', { data: { title: '   ' } });
    expect(res.status()).toBe(400);
    expect(await res.json()).toEqual({ error: 'title is required' });
  });

  test('form-encoded bodies', async ({ request }) => {
    const res = await request.post('/api/todos', { form: { title: 'From a form' } });
    expect(res.status()).toBe(201);
  });

  test('the request fixture keeps cookies between calls', async ({ request }) => {
    // The server issues a session cookie on the first call; later calls send it back,
    // so state persists within this test — and is invisible to every other test.
    await request.post('/api/todos', { data: { title: 'Only mine' } });
    const todos = await (await request.get('/api/todos')).json();
    expect(todos).toHaveLength(3);
  });

  test('auth: 401 before login, 200 after', async ({ request }) => {
    expect((await request.get('/api/me')).status()).toBe(401);

    const login = await request.post('/api/login', { data: { username: 'demo', password: 'secret' } });
    await expect(login).toBeOK();

    expect(await (await request.get('/api/me')).json()).toEqual({ user: 'demo' });
  });
});

test.describe('mixing API and UI', () => {
  test('arrange through the API, assert through the UI', async ({ page }) => {
    // page.request shares the page's cookies: set-up is fast and lands in the same session.
    for (const title of ['Seeded 1', 'Seeded 2', 'Seeded 3']) {
      await page.request.post('/api/todos', { data: { title } });
    }
    await page.goto('/todos');
    await expect(page.getByTestId('todo-list').getByRole('listitem')).toHaveCount(5);
  });

  test('act through the UI, verify through the API', async ({ page }) => {
    await page.goto('/todos');
    await page.getByRole('checkbox', { name: 'Toggle Write a first test' }).check();
    await expect(page.getByTestId('todo-count')).toHaveText('0 items left');

    const todos = await (await page.request.get('/api/todos')).json();
    expect(todos.every((t: { done: boolean }) => t.done)).toBe(true);
  });
});

test('a standalone API context, with its own base URL and headers', async ({ playwright, baseURL }) => {
  const api = await playwright.request.newContext({
    baseURL,
    extraHTTPHeaders: { Accept: 'application/json', 'X-Client': 'playwright-tutorial' },
  });
  expect((await api.get('/api/todos')).ok()).toBe(true);
  await api.dispose();                                      // always dispose what you create
});

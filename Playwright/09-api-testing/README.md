# 09 — API testing

File: [`api.spec.ts`](api.spec.ts)

Playwright includes an HTTP client. You can test APIs on their own — no browser launched
— or use the API to set up and verify UI tests far faster than clicking through them.

---

## The `request` fixture

```ts
test('full CRUD round-trip', async ({ request }) => {
  const created = await request.post('/api/todos', { data: { title: 'API todo' } });
  expect(created.status()).toBe(201);
  const todo = await created.json();

  await request.patch(`/api/todos/${todo.id}`, { data: { done: true } });
  expect((await request.delete(`/api/todos/${todo.id}`)).status()).toBe(204);
});
```

| Method | |
|---|---|
| `get`, `post`, `put`, `patch`, `delete`, `head`, `fetch` | Relative URLs use `baseURL` |
| `{ data }` | JSON body (objects are serialised, `Content-Type` set) |
| `{ form }` | `application/x-www-form-urlencoded` |
| `{ multipart }` | `multipart/form-data`, including files |
| `{ params }` | Query string |
| `{ headers }` | Per-request headers |
| `{ failOnStatusCode: true }` | Throw on non-2xx |

Response: `status()`, `ok()`, `headers()`, `json()`, `text()`, `body()`.
Assertion: `await expect(response).toBeOK()` — its failure message includes the body.

## Cookies persist within a test

The `request` fixture is a context with its own cookie jar. The sample server issues a
session cookie on the first call, and later calls send it back — so a login in one call
authenticates the next:

```ts
expect((await request.get('/api/me')).status()).toBe(401);
await request.post('/api/login', { data: { username: 'demo', password: 'secret' } });
expect(await (await request.get('/api/me')).json()).toEqual({ user: 'demo' });
```

## `page.request` — shares the page's cookies

`request` and `page` are separate contexts. **`page.request`** shares cookies with the
page, which makes it the tool for mixing API and UI:

```ts
// Arrange through the API — fast
for (const title of ['Seeded 1', 'Seeded 2', 'Seeded 3']) {
  await page.request.post('/api/todos', { data: { title } });
}
// Assert through the UI — what the user sees
await page.goto('/todos');
await expect(page.getByTestId('todo-list').getByRole('listitem')).toHaveCount(5);
```

And the reverse: act in the UI, then verify through the API that the change really
persisted.

The sweet spot for most suites: **set up via API, exercise the feature under test via
the UI, verify via whichever is more direct.** Clicking through five screens of setup
in every test is slow and makes each test fail for reasons unrelated to what it tests.

## A standalone context

```ts
const api = await playwright.request.newContext({
  baseURL,
  extraHTTPHeaders: { Authorization: `Bearer ${token}` },
});
// ...
await api.dispose();
```

Use for a different host, fixed auth headers, or setup in `globalSetup`. Dispose what you
create. `extraHTTPHeaders` can also go in the config's `use` block.

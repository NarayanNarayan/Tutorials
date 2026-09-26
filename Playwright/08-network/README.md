# 08 — Network

Files: [`network.spec.ts`](network.spec.ts), [`todos.har`](todos.har)

Playwright sits between the page and the network. You can watch every request, answer it
yourself, change it on the way out or back, or drop it.

---

## Mock a response

```ts
await page.route('**/api/todos', route => route.fulfill({
  json: [{ id: 100, title: 'Mocked todo', done: false }],
}));
await page.goto('/todos');
```

**Register routes before the page makes the request** — usually before `goto`.

This is how you test states that are hard to reach against a real backend:

| State | Route handler |
|---|---|
| Server error | `route.fulfill({ status: 500, json: { error: 'Database on fire' } })` |
| Empty list | `route.fulfill({ json: [] })` |
| Slow network | `await delay(1000); await route.continue()` |
| Network failure | `route.abort()` (or `abort('timedout')`, `'connectionrefused'`, …) |

## Pass through, selectively

```ts
await page.route('**/api/todos', route =>
  route.request().method() === 'POST'
    ? route.fulfill({ status: 500, json: { error: 'Database on fire' } })
    : route.continue());
```

`route.continue()` lets the request go to the real server. `route.fallback()` passes it
to the next matching handler (handlers registered later run first).

## Modify a real response

```ts
await page.route('**/api/todos', async route => {
  const response = await route.fetch();          // real request
  const todos = await response.json();
  todos.push({ id: 999, title: 'Injected by the test', done: false });
  await route.fulfill({ response, json: todos }); // real status + headers, patched body
});
```

## Modify a request

```ts
route.continue({ postData: JSON.stringify({ title: data.title.toUpperCase() }) });
route.continue({ headers: { ...route.request().headers(), 'x-test': '1' } });
```

## URL patterns

| Pattern | Matches |
|---|---|
| `'**/api/todos'` | Glob; `**` crosses `/` |
| `'**/api/slow**'` | Also matches query strings |
| `/\/api\/todos\/\d+$/` | Regex |
| `url => url.pathname.startsWith('/api')` | Predicate on a `URL` |

`page.route` covers one page. `context.route` covers every page in the context,
including popups. `page.unroute(pattern)` removes a handler.

## Observe traffic

```ts
const requestPromise = page.waitForRequest(r => r.url().endsWith('/api/todos') && r.method() === 'POST');
await page.getByLabel('New todo').press('Enter');
const request = await requestPromise;
expect(request.postDataJSON()).toEqual({ title: 'Observed' });
```

Or collect everything with events:

```ts
page.on('request', r => ...);          // also 'response', 'requestfailed', 'requestfinished'
page.on('console', msg => ...);        // console.log/error from the page
page.on('pageerror', err => ...);      // uncaught exceptions
```

Failing a test on any uncaught page error is a cheap, high-value check — an `auto`
fixture ([06](../06-fixtures-and-hooks/)) that collects `pageerror` and asserts the list
is empty in teardown.

## HAR replay

A HAR file is a recording of HTTP traffic. Record once, replay forever — no backend
needed:

```ts
// record (against the real server)
await page.routeFromHAR('todos.har', { url: '**/api/todos', update: true, updateContent: 'embed' });

// replay
await page.routeFromHAR(path.join(import.meta.dirname, 'todos.har'), { url: '**/api/todos' });
```

The committed `todos.har` was recorded from the sample app, then its body was edited to
return "Recorded in a HAR file" — so the test proves the response came from the file, not
the server. Unmatched requests fail by default (`notFound: 'abort'`); pass
`notFound: 'fallback'` to let them through. Strip cookies and tokens from a HAR before
committing it.

## Mocking: how much?

Mock at the boundary you do not own — third-party APIs, payment providers, flaky
services — and to force error states. A suite that mocks your *own* backend everywhere
tests the frontend against a fiction; keep some tests end-to-end against the real thing.

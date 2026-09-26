# 06 — Fixtures and hooks

Files: [`hooks.spec.ts`](hooks.spec.ts), [`fixtures.ts`](fixtures.ts),
[`custom-fixtures.spec.ts`](custom-fixtures.spec.ts)

---

## Hooks

```ts
test.beforeAll(async () => { ... });                // once per worker process
test.beforeEach(async ({ page }, testInfo) => { ... });
test.afterEach(async ({ page }, testInfo) => { ... });
test.afterAll(async () => { ... });                 // once per worker process
```

- Hooks at file level apply to every test in the file; inside a `describe`, only to that
  block. Outer `beforeEach` runs before inner `beforeEach`.
- `beforeEach`/`afterEach` receive the same fixtures as the test, plus `testInfo`
  (`title`, `status`, `expectedStatus`, `retry`, `outputPath()`, …).
- **`beforeAll` is per worker, not per run.** With four workers and `fullyParallel`, a
  file's `beforeAll` can run four times. Do not use it for one-time global setup — use a
  setup project ([10](../10-authentication/)) or `globalSetup` ([13](../13-configuration/)).

## Built-in fixtures

| Fixture | Scope | Is |
|---|---|---|
| `page` | test | A tab in `context` |
| `context` | test | A fresh, isolated browser context |
| `browser` | worker | The shared browser process |
| `request` | test | An API client ([09](../09-api-testing/)) |
| `browserName` | worker | `'chromium'`, `'firefox'` or `'webkit'` |
| `baseURL`, `viewport`, `locale`, … | — | The current value of each `use` option |
| `playwright` | worker | The raw library, e.g. `playwright.request.newContext()` |

Fixtures are **lazy**: a test that does not ask for `page` never opens one.

## Why fixtures beat hooks

A hook runs for every test in scope, whether it needs it or not, and shares state through
`let` variables. A **fixture** is set up only for tests that ask for it, is typed, carries
its own teardown, and composes with other fixtures.

## Writing a fixture

```ts
// fixtures.ts
import { test as base, expect, type Page } from '@playwright/test';

export const test = base.extend<{ todoPage: Page }>({
  todoPage: async ({ page }, use) => {
    await page.goto('/todos');                               // setup
    await expect(page.getByText('Loading todos…')).toBeHidden();
    await use(page);                                         // the test runs here
    // teardown — runs even if the test failed
  },
});
export { expect };
```

```ts
// custom-fixtures.spec.ts
import { test, expect } from './fixtures';

test('a fixture that prepares the page', async ({ todoPage }) => {
  await expect(todoPage.getByTestId('todo-list').getByRole('listitem')).toHaveCount(2);
});
```

Everything before `use()` is setup, everything after is teardown. A fixture can depend on
other fixtures (`todoPage` uses `page`) — Playwright resolves the graph.

## A fixture that creates and cleans up data

```ts
createTodo: async ({ page }, use) => {
  const created: Todo[] = [];
  await use(async (title) => {
    const todo = await (await page.request.post('/api/todos', { data: { title } })).json();
    created.push(todo);
    return todo;
  });
  for (const t of created) await page.request.delete(`/api/todos/${t.id}`);
},
```

The fixture's value is a **function**. The test calls it as often as it needs; the
fixture remembers what it made and deletes it afterwards. This is the pattern to reach for
when your real app, unlike the sample, has shared state between tests.

## Option fixtures

```ts
userName: ['demo', { option: true }],
```

A default value that `test.use({ userName: 'admin' })` or a project's `use` block can
override — the same mechanism as built-ins like `locale` and `viewport`.

## Worker fixtures

```ts
workerTag: [async ({}, use, workerInfo) => {
  await use(`worker-${workerInfo.workerIndex}`);
}, { scope: 'worker' }],
```

Set up once per worker process and shared by all its tests. Right for expensive,
read-only things: a database connection, a seeded account per worker. Worker fixtures
cannot depend on test fixtures like `page`.

Other fixture options: `auto: true` (runs for every test even if not requested — e.g.
failing on console errors), `timeout`, and `box: true` (hide from reports).

## Combining fixture files

```ts
import { mergeTests } from '@playwright/test';
export const test = mergeTests(dbTest, a11yTest);
```

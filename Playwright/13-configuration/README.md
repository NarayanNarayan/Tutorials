# 13 — Configuration and organisation

Files: [`../playwright.config.ts`](../playwright.config.ts),
[`organizing.spec.ts`](organizing.spec.ts)

---

## The config file, option by option

```ts
export default defineConfig({
  testDir: '.',
  testMatch: /\d\d-.*\/.*\.spec\.ts/,
```

Where tests live. The default `testMatch` is `**/*.{test,spec}.{js,ts,mjs}`; this one is
narrowed to the numbered section folders so `app/` and `node_modules/` are never scanned.

```ts
  fullyParallel: true,
  workers: process.env.CI ? 1 : undefined,
```

Playwright runs test **files** in parallel worker processes by default; `fullyParallel`
also runs tests *within* a file in parallel. `workers` defaults to half your CPU cores.
The CI value of 1 is the scaffolder's cautious default for small shared runners — raise
it if your runners have cores to spare.

```ts
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
```

`forbidOnly` fails the run if a stray `test.only` was committed. Retries: a test that
fails then passes is reported as **flaky**, not passed. Treat that as a bug report, not
as a success.

```ts
  timeout: 30_000,
  expect: { timeout: 5_000 },
```

Per test and per assertion ([05](../05-auto-waiting/) has the full table).

```ts
  reporter: process.env.CI ? [['github'], ['html', { open: 'never' }]] : [['list'], ['html', { open: 'never' }]],
```

| Reporter | Output |
|---|---|
| `list` | One line per test (default locally) |
| `line`, `dot` | More compact |
| `html` | Interactive report with traces, screenshots, videos |
| `github` | Failure annotations inline in GitHub PRs |
| `junit`, `json` | For other tools: `['junit', { outputFile: 'results.xml' }]` |
| `blob` | Mergeable output from sharded runs ([15](../15-ci/)) |

```ts
  use: {
    baseURL: 'http://localhost:3100',
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
    testIdAttribute: 'data-testid',
  },
```

`use` sets defaults for every test. Any option here can be overridden per project, per
file, or per describe with `test.use`. Artifact options:

| Option | Values |
|---|---|
| `trace` | `'off'`, `'on'`, `'retain-on-failure'`, `'on-first-retry'`, `'on-all-retries'` |
| `screenshot` | `'off'`, `'on'`, `'only-on-failure'` |
| `video` | `'off'`, `'on'`, `'retain-on-failure'`, `'on-first-retry'` |

Traces are the most useful of the three ([14](../14-debugging/)).

```ts
  projects: [
    { name: 'setup', testMatch: /.*\.setup\.ts/ },
    { name: 'chromium', use: { ...devices['Desktop Chrome'] }, dependencies: ['setup'] },
    ...(process.env.ALL_BROWSERS ? [ firefox, webkit ] : []),
  ],
```

A **project** is the whole suite run under one set of options. Typical uses: one per
browser, one per device, a setup project, a staging vs production `baseURL`. Every
project runs by default; `--project=firefox` picks one.

```ts
  webServer: {
    command: 'node app/server.mjs',
    url: 'http://localhost:3100/api/todos',
    reuseExistingServer: !process.env.CI,
  },
```

Starts the app before the tests and stops it after. It waits for `url` to answer 2xx–3xx.
Locally it reuses a server you already have running; in CI it always starts a fresh one.
Takes an array for several servers.

Also useful: `globalSetup` / `globalTeardown` (a script run once per run),
`outputDir`, `snapshotPathTemplate`, `maxFailures`, `grep` / `grepInvert`.

## Tags

```ts
test('home page loads', { tag: '@smoke' }, async ({ page }) => { ... });
test.describe('todos area', { tag: ['@smoke', '@todos'] }, () => { ... });
```

```bash
npx playwright test --grep @smoke
npx playwright test --grep-invert @slow
npx playwright test --grep "@smoke|@todos"
```

## Annotations

| Call | Effect |
|---|---|
| `test.skip(cond, reason)` | Skip — conditionally, e.g. on one browser |
| `test.fixme(title, fn)` | Known broken; not run |
| `test.fail(cond, reason)` | Expected to fail. **Passes only if the body fails** — tells you when a bug is fixed |
| `test.slow()` | Triples the timeout |
| `test.only(...)` | Run only this. Never commit it (`forbidOnly` catches it) |
| `test.info().annotations.push({ type, description })` | Custom metadata in the report |

## Parameterised tests

A loop that declares tests:

```ts
for (const { user, password, ok } of logins) {
  test(`login ${user}/${password} → ${ok ? 'success' : 'rejected'}`, async ({ request }) => {
    const res = await request.post('/api/login', { data: { username: user, password } });
    expect(res.ok()).toBe(ok);
  });
}
```

Put the parameters in the title — titles must be unique. For parameterising a whole
suite (say, per tenant), use projects plus an option fixture instead.

## Per-block configuration

```ts
test.describe('configured block', () => {
  test.use({ viewport: { width: 600, height: 400 }, locale: 'en-GB' });
  test.describe.configure({ retries: 1, timeout: 20_000 });
});
```

## Serial mode

```ts
test.describe.configure({ mode: 'serial' });
```

Tests in the block run in order in one worker, and one failure skips the rest. It exists
for genuinely sequential flows with very expensive setup. Most "these tests depend on
each other" situations are better solved with a fixture or API setup, keeping each test
independent.

## Parallelism and isolation

Workers are separate **processes**: module-level variables are not shared between them,
and `beforeAll` runs once per worker. `testInfo.workerIndex` and `parallelIndex` let you
give each worker its own resources, like a user account or database schema.

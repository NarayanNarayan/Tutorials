# 10 — Authentication

Files: [`auth.setup.ts`](auth.setup.ts), [`auth.spec.ts`](auth.spec.ts), [`paths.ts`](paths.ts)

Logging in through the UI at the start of every test is slow and makes every test
depend on the login page. Instead: log in **once**, save the session, and start other
tests already signed in.

---

## 1. A setup project

```ts
// playwright.config.ts
projects: [
  { name: 'setup', testMatch: /.*\.setup\.ts/ },
  { name: 'chromium', use: { ...devices['Desktop Chrome'] }, dependencies: ['setup'] },
],
```

`dependencies` makes `setup` run to completion before `chromium` starts — even when you
filter the run to a single file. Setup runs show in the report and trace viewer like any
test, which makes a broken login easy to diagnose.

## 2. Log in and save the state

```ts
// auth.setup.ts
setup('authenticate as demo', async ({ page }) => {
  await page.goto('/login');
  await page.getByLabel('Username').fill('demo');
  await page.getByLabel('Password').fill('secret');
  await page.getByRole('button', { name: 'Sign in' }).click();
  await expect(page.getByText('Welcome back, demo!')).toBeVisible();   // wait for it to finish
  await page.context().storageState({ path: USER_STATE });
});
```

`storageState` writes cookies and localStorage to JSON:

```json
{ "cookies": [{ "name": "sid", "value": "0c72a0be-…", "domain": "localhost", "httpOnly": true, … }],
  "origins": [] }
```

That file **is a live login**. `playwright/.auth/` is git-ignored — keep it that way.

A spec file may not import from a `*.setup.ts` file (Playwright refuses: *"test file
should not import test file"*), so the path lives in [`paths.ts`](paths.ts).

## 3. Use it

```ts
test.use({ storageState: USER_STATE });          // per file or describe
```

or for a whole project:

```ts
{ name: 'chromium', use: { ...devices['Desktop Chrome'], storageState: USER_STATE }, dependencies: ['setup'] }
```

Tests that must be signed out simply don't set it (or set
`storageState: { cookies: [], origins: [] }` to override a project default).

## The shared-session trap

The first draft of the sign-out test loaded `USER_STATE` into its own context and
clicked "Sign out". Its reasoning was that a separate context is isolated, and that
reasoning is wrong.

The file holds a **copy of the cookie**. The session it points to lives **on the
server**, and every test using `USER_STATE` points at the same one. Signing out would
end that session for every signed-in test running in parallel at that moment, and they
would fail in ways that have nothing to do with their own code.

Same problem, quieter: tests sharing a session also share its server-side data — in this
app, the todo list.

**Rule: tests that mutate the session, or per-user data, need a session of their own.**
Options:

- Log in fresh in that test — via the API, it costs one request:
  `await page.request.post('/api/login', { data: { ... } })`.
- One account per worker: a worker-scoped fixture that logs in as `user-${workerIndex}`
  ([06](../06-fixtures-and-hooks/)).

## Multiple roles

Save one state file per role in setup (`admin.json`, `user.json`), then:

```ts
test.describe('admin area', () => {
  test.use({ storageState: 'playwright/.auth/admin.json' });
  ...
});
```

For two users interacting in one test, create two contexts — see
*"two users at once, in two contexts"* in the spec.

## Logging in through the API

If the app has a login endpoint, the setup can skip the UI entirely:

```ts
await request.post('/api/login', { data: { username: 'demo', password: 'secret' } });
await request.storageState({ path: USER_STATE });
```

Keep at least one test that logs in through the real UI, so the login page itself stays
covered.

## Session lifetime

The sample server keeps sessions in memory, so a saved state is only valid while that
server process runs. The setup project re-runs on every `npx playwright test`, so this
never bites here. With a real app, also mind token expiry during long runs.

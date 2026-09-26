# 16 — Reference

---

## Cheat sheet

### Locate

```ts
page.getByRole('button', { name: 'Save' })          page.getByRole('heading', { level: 2 })
page.getByLabel('Email')                            page.getByPlaceholder('Search')
page.getByText('Welcome')                           page.getByText(/^Total: \d+/)
page.getByTestId('cart')                            page.getByTitle('Close')
page.locator('css=.x') / page.locator('xpath=//x')  page.frameLocator('iframe').getBy…

loc.filter({ hasText: 'x' })   loc.filter({ has: other })   loc.filter({ hasNot: other })
loc.first() / loc.last() / loc.nth(i)                a.or(b) / a.and(b)
```

### Act

```ts
await loc.click()          await loc.dblclick()        await loc.click({ button: 'right' })
await loc.fill('text')     await loc.clear()           await loc.pressSequentially('abc')
await loc.press('Enter')   await loc.check()           await loc.uncheck()
await loc.selectOption('v')                            await loc.setInputFiles('file.txt')
await loc.hover()          await loc.focus()           await src.dragTo(dst)
await page.goto('/path')   await page.reload()         await page.goBack()
```

### Assert (web-first — always `await`)

```ts
await expect(loc).toBeVisible()        .toBeHidden()        .toBeEnabled()     .toBeDisabled()
await expect(loc).toBeChecked()        .toBeFocused()       .toBeEditable()    .toBeEmpty()
await expect(loc).toHaveText('x')      .toContainText('x')  .toHaveValue('x')  .toHaveCount(n)
await expect(loc).toHaveAttribute('k', 'v')  .toHaveClass(/x/)  .toHaveCSS('k', 'v')
await expect(loc).toMatchAriaSnapshot(`...`)  .toHaveScreenshot()
await expect(page).toHaveURL('/x')     .toHaveTitle('x')
await expect(response).toBeOK()
await expect.soft(loc)…        await expect.poll(fn).toBe(x)        await expect(fn).toPass()
```

### Wait (when an assertion won't do — start the wait before the action)

```ts
const p = page.waitForResponse('**/api/x');   await action;   const r = await p;
page.waitForRequest(...)   page.waitForURL('**/x')   page.waitForEvent('popup' | 'download' | 'dialog')
loc.waitFor({ state: 'visible' | 'hidden' | 'attached' | 'detached' })
```

### Network

```ts
await page.route('**/api/x', r => r.fulfill({ status: 200, json: {...} }));
await page.route('**/api/x', r => r.abort());
await page.route('**/api/x', async r => { const res = await r.fetch(); await r.fulfill({ response: res, json: … }) });
await page.routeFromHAR('file.har', { url: '**/api/**' });
page.on('request' | 'response' | 'console' | 'pageerror', fn)
```

### Structure

```ts
test('t', { tag: '@smoke' }, async ({ page }) => {})     test.describe('d', () => {})
test.beforeEach / afterEach / beforeAll / afterAll         test.use({ … })
test.skip(cond, why)  test.fixme()  test.fail()  test.slow()  test.only()   // never commit only
await test.step('name', async () => {})                    test.info().outputPath('f')
test.describe.configure({ mode: 'serial' | 'parallel', retries, timeout })
```

### CLI

```bash
npx playwright test [filter] [--project=x] [-g "title"] [--grep @tag] [--headed] [--ui] [--debug]
npx playwright test --repeat-each=10 --workers=4 --retries=0 --last-failed --shard=1/3
npx playwright test --update-snapshots
npx playwright show-report | show-trace trace.zip | codegen <url> | install --with-deps
```

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| `Executable doesn't exist at …ms-playwright…` | Browsers not installed for this Playwright version | `npx playwright install` |
| Host missing dependencies (Linux) | OS libraries missing | `npx playwright install --with-deps` or use the Docker image |
| `strict mode violation: … resolved to N elements` | Ambiguous locator | Filter it, use `exact: true`, or scope to a container |
| Action times out: *element is not visible / enabled / stable* | The page genuinely isn't ready, or a check is failing for a real reason | Read the call log; assert on the state you expect first; avoid `force` |
| Action times out: *element intercepts pointer events* | An overlay, cookie banner or spinner is on top | Dismiss/wait for the overlay; `page.addLocatorHandler` for random pop-ups |
| Assertion passes locally, fails in CI | Timing, viewport, locale, fonts, or data differ | Open the CI trace; pin viewport/locale/timezone; don't use sleeps |
| Test passes alone, fails in the full run | Shared state between tests | Make each test create its own data; see the shared-session trap in [10](../10-authentication/) |
| `waitForEvent`/`waitForResponse` hangs | The wait was started after the event fired | Create the promise **before** the action |
| Nothing happens, test ends early | Missing `await` | Await every Playwright call; enable `no-floating-promises` |
| `test file … should not import test file …` | A spec imports another spec or setup file | Move shared code to a plain `.ts` module |
| Screenshot mismatch on another machine | Baselines are per OS and browser | Generate and compare in the same Docker image |
| `webServer` timeout | App slow to start, or wrong `url` | Check the URL returns 2xx–3xx; raise `webServer.timeout` |
| Mobile viewport reports ~980 px wide | Page lacks `<meta name="viewport">` | Fix the page — a real phone behaves the same |

---

## Glossary

| Term | Meaning |
|---|---|
| **Browser** | A launched browser process (Chromium, Firefox or WebKit). Shared per worker. |
| **Browser context** | An isolated profile inside a browser: its own cookies, storage, cache. One per test. |
| **Page** | A tab in a context. |
| **Locator** | A lazy, retrying description of how to find element(s). |
| **Actionability** | The checks (visible, stable, enabled, …) an action waits for. |
| **Web-first assertion** | An `await expect(locator)` assertion that retries until it passes. |
| **Fixture** | A value a test requests by name, with its own setup and teardown. |
| **Worker** | A test-runner process. Tests in different workers share nothing in memory. |
| **Project** | The suite run with one set of options (a browser, a device, an environment). |
| **Setup project** | A project other projects depend on — e.g. logging in once. |
| **Storage state** | Saved cookies + localStorage, used to start a context already signed in. |
| **Trace** | A recording of a test run for the trace viewer. |
| **HAR** | HTTP Archive — a recording of network traffic, replayable with `routeFromHAR`. |
| **ARIA snapshot** | A YAML description of the accessibility tree, used as an assertion. |
| **Shard** | One slice of the suite when splitting it across machines. |
| **Flaky** | Failed, then passed on retry. A bug, not a pass. |

---

## Further reading

- Docs: https://playwright.dev/docs/intro
- Best practices: https://playwright.dev/docs/best-practices
- API reference: https://playwright.dev/docs/api/class-playwright
- Release notes (read these when upgrading): https://playwright.dev/docs/release-notes
- Other languages: Playwright also has official Python, Java and .NET bindings, with the same
  concepts and near-identical APIs — only the test-runner parts differ.

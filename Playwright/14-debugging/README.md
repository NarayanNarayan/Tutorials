# 14 — Debugging

File: [`steps-and-reporting.spec.ts`](steps-and-reporting.spec.ts)

---

## UI mode — start here

```bash
npx playwright test --ui
```

A test explorer with a **timeline**: every action, with a DOM snapshot before and after,
the network log, console output, and the source line. You can hover the timeline to
scrub, pick locators from the snapshot, filter by tag or project, and **watch mode**
re-runs tests when you save. For writing and fixing tests, this is the main tool.

## Headed and slow

```bash
npx playwright test 03-actions --headed
npx playwright test 03-actions --headed --workers=1
```

To slow each action down, set `use: { launchOptions: { slowMo: 500 } }`.

## The inspector

```bash
npx playwright test actions.spec.ts:21 --debug
```

Opens a headed browser and the Playwright Inspector, paused before the first action.
Step through, see which element each locator resolves to, and try locators live. To
pause at a specific point, put `await page.pause()` in the test and run with `--headed`
or `--debug`. Remove it before committing.

## Traces — debugging failures you did not see

A trace records a whole test run: actions, DOM snapshots, network, console, and source.
The config records one whenever a test is retried (`trace: 'on-first-retry'`) — exactly
the runs you will want to look at.

```bash
npx playwright test --trace on                 # force a trace for every test
npx playwright show-trace test-results/<test>/trace.zip
```

The HTML report links traces too. In CI, upload `playwright-report/` as an artifact
([15](../15-ci/)), download it, and open it. A trace is the next best thing to having
watched the failure happen: you can see what the page showed at the moment an assertion
failed.

A trace contains everything the page showed and sent, **including credentials and
tokens**. Treat trace files as sensitive.

## Codegen — recording tests

```bash
npm run codegen                    # = npx playwright codegen http://localhost:3100
```

Click around; Playwright writes the test, choosing role-based locators. The toolbar also
generates assertions (visibility, text, value, ARIA snapshot). Recording is a way to
start a test and to discover locators. Treat the output as a draft: tidy it, remove
incidental steps, and add the assertions that make it a test.

Options: `--device="iPhone 15"`, `--viewport-size=800,600`, `--save-storage=auth.json`,
`--load-storage=auth.json`, `--target=python` (or `java`, `csharp`).

## In the test: steps, attachments, messages

```ts
await test.step('add a todo', async () => {
  await page.getByLabel('New todo').fill('Stepped');
  await page.getByLabel('New todo').press('Enter');
});
```

Steps group actions in the report and trace, so a failure reads *"add a todo › fill"*
instead of a flat list of 40 actions. Page-object methods are good candidates. With
`{ box: true }` a failure inside is reported at the step's call site, not deep in the
helper.

```ts
await testInfo.attach('todos.json', { body: JSON.stringify(todos, null, 2), contentType: 'application/json' });
await expect(items, 'the seed data should have 2 todos').toHaveCount(2);
```

## Reading a failure

A Playwright failure message contains, in order:

1. The assertion or action and what it expected vs received.
2. The **call log** — every retry: *"13 × locator resolved to 2 elements"*. This line
   often answers the question on its own.
3. The source line.
4. Paths to the screenshot, video, trace and an `error-context.md` (an ARIA snapshot of
   the page at failure — handy to paste into an issue or an AI assistant).

## Verbose logs

```bash
DEBUG=pw:api npx playwright test            # every API call   (PowerShell: $env:DEBUG="pw:api")
DEBUG=pw:browser npx playwright test        # browser process output
```

## Hunting flakiness

```bash
npx playwright test --repeat-each=10          # run each test 10 times
npx playwright test --repeat-each=10 --workers=8   # add load to shake out races
npx playwright test --fail-on-flaky-tests     # treat "flaky" as a failure
npx playwright test --last-failed             # re-run just the failures
```

This tutorial's suite was run with `--repeat-each=5`: 671 runs, no flaky results.

# 05 — Auto-waiting

File: [`waiting.spec.ts`](waiting.spec.ts)

Most UI test flakiness comes from timing: the test acts before the page is ready. Playwright
removes most of it by making every action and assertion wait for the right moment by
itself.

---

## Actionability checks

Before acting, Playwright waits until the element passes the checks for that action:

| Check | Meaning | click | fill | check | hover | selectOption |
|---|---|:-:|:-:|:-:|:-:|:-:|
| Attached | In the DOM | ✓ | ✓ | ✓ | ✓ | ✓ |
| Visible | Non-empty box, not `visibility:hidden` | ✓ | ✓ | ✓ | ✓ | ✓ |
| Stable | Not animating (same box two frames running) | ✓ | | ✓ | ✓ | |
| Receives events | Not covered by another element | ✓ | | ✓ | ✓ | |
| Enabled | Not `disabled` | ✓ | ✓ | ✓ | | ✓ |
| Editable | Enabled and not `readonly` | | ✓ | | | |

So these just work:

```ts
// Hidden for 2 s after load — click waits for it to appear.
await page.getByRole('button', { name: 'I appear late' }).click();

// Disabled until the page enables it 500 ms later — click waits for enabled.
await page.getByRole('button', { name: 'Submit' }).click();
```

If the checks never pass, the action fails when the test timeout runs out, and the error
says which check was failing:

```ts
await submit.click({ trial: true, timeout: 500 });
// ... element is not enabled
```

`trial: true` runs the checks without performing the action — useful for asserting
"this *could* be clicked".

## Assertions wait too

Web-first assertions ([04](../04-assertions/)) retry until the page matches. Together with
actionability that covers the vast majority of cases: act, then assert on the outcome.

```ts
await page.getByRole('button', { name: 'Load data' }).click();
await expect(page.locator('#data-result')).toHaveText('Loaded after 1500 ms');
```

## Bypassing the checks

`click({ force: true })` skips some checks; `dispatchEvent('click')` skips all of them.
Both make the test pass against a page a real user **could not** operate — a button
behind a modal, a hidden control. When an action times out, the checks are usually
telling you something true about the page. Find out what before reaching for `force`.

## The explicit waits you actually need

| Situation | Use |
|---|---|
| Need a network response's data | `page.waitForResponse(predicate)` |
| Need to inspect an outgoing request | `page.waitForRequest(predicate)` |
| Navigation without a visible change to assert on | `page.waitForURL('**/todos')` |
| Need an element to appear, without asserting | `locator.waitFor({ state: 'visible' })` |
| A new tab, download, dialog, file chooser | `page.waitForEvent(...)` |
| Special load state | `page.waitForLoadState('load' \| 'domcontentloaded' \| 'networkidle')` |

All the event-style waits share one rule: **create the promise before the action**.

```ts
const responsePromise = page.waitForResponse(r => r.url().includes('/api/slow'));
await page.getByRole('button', { name: 'Load data' }).click();
const response = await responsePromise;
```

`waitForLoadState('networkidle')` is discouraged: modern apps with polling, analytics or
websockets may never go idle, and "idle" says nothing about whether the UI is ready.
Assert on the UI instead.

## Never: `page.waitForTimeout`

```ts
await page.waitForTimeout(2000);   // don't
```

A fixed sleep is too short on a slow CI runner and too long everywhere else. It is the
single most reliable way to write a test that is both slow *and* flaky. It exists for
debugging. Replace it with an assertion on the thing you were waiting for.

## Timeouts, for reference

| Timeout | Default | Set in config |
|---|---|---|
| Test | 30 s | `timeout` |
| `expect` assertion | 5 s | `expect.timeout` |
| Action | none (bounded by test) | `use.actionTimeout` |
| Navigation | none (bounded by test) | `use.navigationTimeout` |
| `webServer` startup | 60 s | `webServer.timeout` |
| Whole run | none | `globalTimeout` |

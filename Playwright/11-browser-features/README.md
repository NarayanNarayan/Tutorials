# 11 — Browser features

Files: [`dialogs-tabs-frames.spec.ts`](dialogs-tabs-frames.spec.ts),
[`emulation.spec.ts`](emulation.spec.ts)

---

## Dialogs

`alert`, `confirm`, `prompt` and `beforeunload` are **dismissed automatically** unless
you listen for them. So a `confirm` returns `false` by default:

```ts
await page.getByRole('button', { name: 'Delete account' }).click();
await expect(page.locator('#dialog-result')).toHaveText('Deletion cancelled');
```

To accept, or to check the message, register a handler **before** the click:

```ts
page.once('dialog', async dialog => {
  expect(dialog.message()).toBe('Really delete your account?');
  await dialog.accept();              // or dialog.accept('text') for a prompt
});
await page.getByRole('button', { name: 'Delete account' }).click();
```

Use `once`, not `on`. A lingering `on` handler silently changes how every later dialog
in the test behaves. A handler that neither accepts nor dismisses leaves the page stuck,
and the click never completes.

(These are native browser dialogs. An in-page modal built from `<div role="dialog">` is
just DOM — use normal locators.)

## New tabs and popups

```ts
const pagePromise = context.waitForEvent('page');   // or page.waitForEvent('popup')
await page.getByRole('link', { name: 'Open todos in a new tab' }).click();
const newTab = await pagePromise;
await expect(newTab).toHaveURL('/todos');
```

The new tab is an ordinary `Page` in the same context: same cookies, all the same API.

## Iframes

Locators do **not** cross into iframes on their own. Enter the frame explicitly:

```ts
const frame = page.frameLocator('iframe[title="Embedded widget"]');
// or: page.getByTitle('Embedded widget').contentFrame()
await frame.getByLabel('Coupon').fill('SAVE10');
await frame.getByRole('button', { name: 'Apply' }).click();
await expect(frame.getByText('10% off applied')).toBeVisible();
```

Nested frames chain: `page.frameLocator('#outer').frameLocator('#inner')`.

## Running code in the page

```ts
const title = await page.evaluate(() => document.title);
const sum = await page.evaluate(([a, b]) => a + b, [2, 3]);   // pass args explicitly
const tag = await page.getByLabel('Country').evaluate(el => el.tagName);
```

The function is serialised and runs **in the browser**. It cannot see variables from
your test — pass them as the argument. Return values must be serialisable.

| API | Use |
|---|---|
| `page.addInitScript(fn)` | Runs before any page script on every navigation — stub globals, set flags |
| `page.exposeFunction(name, fn)` | Lets the page call a Node function |
| `page.evaluateHandle(fn)` | Returns a handle to a non-serialisable object |

Use `evaluate` for setup and inspection, not to drive the UI. A test that sets state
with `evaluate` has not shown that a user could reach that state.

---

## Emulation

Everything below is a `use` option. Set it in the config, per project, or per file or
describe with `test.use`.

| Option | Example |
|---|---|
| Device preset | `test.use({ ...devices['Pixel 7'] })` — viewport, UA, touch, scale |
| `viewport` | `{ width: 800, height: 600 }`; `page.setViewportSize()` mid-test |
| `locale` | `'de-DE'` → `1.234.567,89` |
| `timezoneId` | `'Asia/Kolkata'` |
| `colorScheme` | `'dark'`; `page.emulateMedia({ colorScheme })` mid-test |
| `geolocation` + `permissions` | `{ latitude, longitude }`, `['geolocation']` |
| `offline` | `context.setOffline(true)` |
| `javaScriptEnabled`, `userAgent`, `extraHTTPHeaders`, `httpCredentials` | |

Playwright 1.63 ships 207 device presets; list them with
`node -e "console.log(Object.keys(require('@playwright/test').devices))"`.

### The viewport meta trap

The first run of the mobile test reported `Viewport: 981x1996` instead of `412x839`.
The pages had no `<meta name="viewport" content="width=device-width">`, and without it a
mobile browser lays the page out at a desktop-like ~980 px and zooms out — exactly what a
real phone does. The emulation was right and the app was wrong. The meta tag is now in
every page.

Device emulation is not a real device. It is excellent for layout and touch behaviour,
but it will not catch problems specific to a real phone's browser.

## Controlling time

`page.clock` replaces `Date`, `setTimeout`, `setInterval` and friends inside the page.

```ts
await page.clock.setFixedTime(new Date('2030-01-01T09:30:00Z'));  // Date.now() is frozen; timers still run

await page.clock.install({ time: new Date('2030-01-01T00:00:00Z') });  // full control
await page.goto('/playground');
await page.clock.fastForward(2000);       // a 2-second timer fires instantly
await page.clock.fastForward('00:03');    // mm:ss or hh:mm:ss
await page.clock.pauseAt(new Date('2030-01-01T12:00:00Z'));
await page.clock.runFor(5000);            // fires every timer due in the next 5 s, in order
```

Install the clock **before** `goto`, so the page's timers are created against the fake
clock. Use it for session timeouts, countdowns, "posted 3 minutes ago", and for freezing
time before screenshots ([12](../12-snapshots/)).

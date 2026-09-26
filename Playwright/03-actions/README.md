# 03 — Actions

File: [`actions.spec.ts`](actions.spec.ts)

Every action first waits for its target to be **actionable** — attached, visible, stable,
enabled, and not covered by something else ([05](../05-auto-waiting/)). You do not need a
wait before a click.

---

## Text input

| Action | Does |
|---|---|
| `fill('text')` | Focuses, clears, sets the value, fires `input`. Use this by default. |
| `clear()` | Empties the field. |
| `pressSequentially('text', { delay })` | Types key by key, firing every keydown/keyup. For autocomplete and per-keystroke handlers. |
| `press('Enter')` | One key or chord. |

`fill` works on `<input>`, `<textarea>` and `contenteditable`. Date inputs take ISO format
(`'2026-10-01'`), whatever the display locale.

## Choices

```ts
await page.getByLabel('Country').selectOption('uk');                 // by value
await page.getByLabel('Country').selectOption({ label: 'India' });   // by visible label
await page.getByRole('radio', { name: 'Pro' }).check();
await page.getByLabel('I accept the terms').check();
await page.getByLabel('I accept the terms').setChecked(false);
```

`check()` verifies the box actually ended up checked, and fails if the page's handler
undid it — more than a click would tell you.

## Keyboard

```ts
await input.press('Enter');
await input.press('Shift+A');
await input.press('ControlOrMeta+a');     // Ctrl on Windows/Linux, Cmd on macOS
await page.keyboard.type('anything');     // types into whatever has focus
await page.keyboard.down('Shift');        // hold ... and release with .up()
```

Key names follow the DOM `KeyboardEvent.key` values: `Enter`, `Tab`, `Escape`,
`ArrowDown`, `Backspace`, `F1`, `a`, `A`, …

## Mouse

```ts
await button.hover();
await button.dblclick();
await button.click({ button: 'right' });
await button.click({ modifiers: ['Shift'] });
await button.click({ position: { x: 5, y: 5 } });  // relative to the element's top-left
await source.dragTo(target);
```

`dragTo` works with HTML5 drag-and-drop (as in the playground) and mouse-event based
libraries alike. For fiddly custom widgets, drive `page.mouse` directly:
`move`, `down`, `move` (with `steps`), `up`.

## Files

```ts
await upload.setInputFiles('03-actions/fixtures/notes.txt');
await upload.setInputFiles([{ name: 'a.csv', mimeType: 'text/csv', buffer: Buffer.from('x,y\n') }]);
await upload.setInputFiles([]);           // clear
```

In-memory files need nothing on disk — handy for generated data. If the app opens a file
chooser from a button instead of exposing an `<input type=file>`:

```ts
const chooser = page.waitForEvent('filechooser');
await page.getByRole('button', { name: 'Upload' }).click();
await (await chooser).setFiles('file.pdf');
```

## Downloads

```ts
const downloadPromise = page.waitForEvent('download');   // 1. start listening
await page.getByRole('button', { name: 'Download report' }).click();  // 2. trigger
const download = await downloadPromise;                  // 3. await
await download.saveAs(test.info().outputPath('report.csv'));
```

**Listen before you trigger.** If you click first and then call `waitForEvent`, a fast
event can fire in between and your wait hangs until timeout. This pattern — create the
promise, act, await the promise — recurs for popups, dialogs, requests and responses.

`test.info().outputPath()` gives a per-test path under `test-results/`, so parallel tests
never overwrite each other's files.

## Focus and scrolling

`focus()`, `blur()` and `scrollIntoViewIfNeeded()` exist, but actions already focus and
scroll as needed. Reach for them only when focus or scroll position is what you are
testing.

## Common options

| Option | On | Effect |
|---|---|---|
| `timeout` | all | Per-action timeout (default: unlimited, bounded by the test timeout) |
| `trial: true` | click, check, hover… | Run the actionability checks without acting |
| `force: true` | click, check, fill… | Skip some checks — see [05](../05-auto-waiting/) before using |
| `noWaitAfter` | click, press | Deprecated — has no effect on most actions; leave it out |

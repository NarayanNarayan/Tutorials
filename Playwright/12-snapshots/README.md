# 12 — Snapshots

Files: [`aria.spec.ts`](aria.spec.ts), [`visual.spec.ts`](visual.spec.ts),
[`hide-volatile.css`](hide-volatile.css)

A snapshot assertion compares the page against a stored reference. Playwright has two
kinds, and the first is far easier to live with.

---

## ARIA snapshots

Compare the **accessibility tree** — roles, names, states — written as YAML:

```ts
await expect(page.locator('form')).toMatchAriaSnapshot(`
  - text: Username
  - textbox "Username"
  - text: Password
  - textbox "Password"
  - paragraph:
    - checkbox "Remember me"
    - text: Remember me
  - button "Sign in"
  - alert
`);
```

Why they are good:

- **Identical on every OS and browser.** No fonts, no pixels.
- They check structure and semantics, so they double as a light accessibility check.
- Readable diffs — the first draft of this test omitted the `paragraph` wrapper and the
  empty `alert`, and the failure showed exactly those lines.

**Partial matching** — anything you leave out is ignored, and values can be regexes:

```ts
await expect(page.getByTestId('todo-list')).toMatchAriaSnapshot(`
  - list "Todo items":
    - listitem:
      - checkbox "Toggle Read the Playwright docs" [checked]
    - listitem:
      - button /Delete/
`);
```

States appear in brackets: `[checked]`, `[disabled]`, `[expanded]`, `[pressed]`,
`[selected]`, `[level=2]`.

**Getting the YAML:** `await locator.ariaSnapshot()` returns it; the UI mode and codegen
have an "assert snapshot" tool; and `--update-snapshots` will fill in or fix snapshots
for you (by default it writes a patch you review, rather than editing your source).

**Snapshots in files:** `toMatchAriaSnapshot({ name: 'home-nav.aria.yml' })` stores the
YAML next to the spec, in `aria.spec.ts-snapshots/`.

## Visual comparisons

```ts
await expect(page.locator('form')).toHaveScreenshot('login-form.png');
```

The first run writes the baseline and fails. Later runs compare pixel by pixel. On a
mismatch you get expected, actual and diff images in the HTML report.

**Baselines are per browser and per platform.** This tutorial's baselines are named
`login-form-chromium-win32.png`: rendering differs between Windows, macOS and Linux,
fonts especially, so a baseline made on your laptop will fail in Linux CI. That is why
these tests are tagged `@visual` and excluded from the default run:

```ts
// playwright.config.ts
grepInvert: process.env.VISUAL ? undefined : /@visual/,
```

```bash
npm run test:visual                          # run them
npm run test:visual -- --update-snapshots    # accept the current rendering as the baseline
```

The practical approach for a team is to **generate and check baselines in one
environment only** — the official Playwright Docker image in CI ([15](../15-ci/)).

### Keeping screenshots stable

| Source of noise | Fix |
|---|---|
| Clocks, dates | `page.clock.setFixedTime(...)` before `goto` |
| Animations, caret | `animations: 'disabled'` (default), `caret: 'hide'` (default) |
| Ads, avatars, embeds | `mask: [locator]` paints them over |
| Anything else volatile | `stylePath: 'hide.css'` injects CSS only while capturing |
| Anti-aliasing | `maxDiffPixels: 100` or `maxDiffPixelRatio: 0.01` — sparingly |
| Different content | Mock the data ([08](../08-network/)) |

Screenshot small, meaningful regions rather than whole pages. A full-page baseline
breaks whenever anything anywhere changes, and people learn to update it without looking.

## Plain screenshots

`page.screenshot()` and `locator.screenshot()` just save an image — no assertion. Attach
them to the report with `testInfo.attach`. The config also takes one automatically on
failure (`screenshot: 'only-on-failure'`).

## Which to use

ARIA snapshots for structure and content — they are cheap to run everywhere. Visual
snapshots for things only pixels can show: layout, styling, a chart. Most suites need
many of the first and a few of the second.

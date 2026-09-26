# 04 — Assertions

File: [`assertions.spec.ts`](assertions.spec.ts)

Playwright has two kinds of assertion, and mixing them up is the single biggest source of
flaky tests.

---

## Web-first assertions retry

```ts
await expect(page.locator('#data-result')).toHaveText('Loaded after 1500 ms');
```

Takes a **locator** (or page), is **awaited**, and re-checks until it passes or
`expect.timeout` (5 s here) runs out. The API behind that text takes 1.5 s; the assertion
just waits.

## Generic assertions do not

```ts
expect(todos).toHaveLength(2);
```

Takes a **plain value**, is not awaited, checks once. Right for data you already hold —
API responses, computed values. Wrong for anything on a page:

```ts
await page.getByRole('button', { name: 'Load data' }).click();

const text = await page.locator('#data-result').textContent();
expect(text).toBe('Loading…');         // reads ONCE — still loading

await expect(page.locator('#data-result')).toHaveText('Loaded after 1500 ms');  // waits
```

The test in the file demonstrates this: the one-shot read sees `Loading…`. **Rule: if
the value comes from the page, use `await expect(locator)`.** Reading with
`textContent()`/`isVisible()`/`count()` and then asserting throws the retry away.

## Locator assertions

| Assertion | Checks |
|---|---|
| `toBeVisible()` / `toBeHidden()` | Rendered with a non-empty box / not |
| `toBeAttached()` | In the DOM, visible or not |
| `toBeEnabled()` / `toBeDisabled()` | Form control state |
| `toBeChecked()` | Checkbox / radio |
| `toBeEditable()`, `toBeEmpty()`, `toBeFocused()` | |
| `toBeInViewport()` | Intersects the viewport |
| `toHaveText(t)` | Full text (normalised whitespace); string, regex, or array |
| `toContainText(t)` | Substring; string, regex, or array |
| `toHaveValue(v)` / `toHaveValues([...])` | Input value / multi-select |
| `toHaveAttribute(name, v)` | |
| `toHaveClass(v)` / `toContainClass(v)` | Full class string or regex / contains class |
| `toHaveCSS(prop, v)` | Computed style |
| `toHaveId(id)` | |
| `toHaveCount(n)` | Number of matches |
| `toHaveAccessibleName(n)`, `toHaveRole(r)` | Accessibility |
| `toMatchAriaSnapshot(yaml)` | Accessibility tree ([12](../12-snapshots/)) |
| `toHaveScreenshot()` | Pixels ([12](../12-snapshots/)) |

Page assertions: `toHaveTitle`, `toHaveURL`, `toHaveScreenshot`.
API response assertion: `toBeOK()` ([09](../09-api-testing/)).

**Arrays** assert on every match, in order:

```ts
await expect(rows.locator('td:first-child')).toHaveText(['Alice', 'Bob', 'Carol']);
```

**Negation** also retries: `not.toBeVisible()` waits for the element to disappear.

## Generic assertions

The usual Jest-style set: `toBe`, `toEqual`, `toStrictEqual`, `toMatchObject`,
`toContain`, `toHaveLength`, `toHaveProperty`, `toBeGreaterThan`, `toBeTruthy`,
`toThrow`, and the asymmetric matchers `expect.any(Number)`, `expect.objectContaining`,
`expect.arrayContaining`, `expect.stringMatching`.

## Modifiers

**Timeout and message**

```ts
await expect(page.getByRole('button', { name: 'I appear late' }), 'the late button should show up')
  .toBeVisible({ timeout: 10_000 });
```

The message replaces the generic one in the report — worth it for anything non-obvious.

**Soft assertions** record the failure and carry on, so one run reports every problem:

```ts
await expect.soft(page.getByLabel('Full name')).toBeEmpty();
await expect.soft(page.getByLabel('Country')).toHaveValue('');
expect(test.info().errors).toHaveLength(0);   // optional: stop here if any failed
```

**`expect.poll`** turns any async function into a retrying assertion:

```ts
await expect.poll(async () => (await (await request.get('/api/todos')).json()).length,
  { intervals: [100, 250, 500], timeout: 5_000 }).toBe(3);
```

**`toPass`** retries a whole block — for flows where the retry has to repeat an action:

```ts
await expect(async () => {
  await page.getByRole('button', { name: 'Show toast' }).click();
  await expect(page.getByText('Saved!')).toBeVisible({ timeout: 500 });
}).toPass({ timeout: 5_000 });
```

`toPass` has **no timeout by default** — always pass one.

## Configuring timeouts

```ts
// playwright.config.ts
expect: { timeout: 5_000 },
```

Keep it short. A long expect timeout does not fix flakiness — it only makes failing
tests slow to fail.

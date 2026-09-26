# 02 — Locators

File: [`locators.spec.ts`](locators.spec.ts)

A **locator** describes how to find an element. It is lazy — nothing is looked up until
you act or assert — and it is re-resolved every time you use it. That is what lets
Playwright retry: if the element is not there yet, or has been replaced by a re-render,
the next attempt simply finds it again.

---

## Which locator to use

In order of preference:

| Locator | Finds by | Use for |
|---|---|---|
| `getByRole(role, { name })` | ARIA role + accessible name | Almost everything: buttons, links, inputs, headings, rows |
| `getByLabel(text)` | `<label>`, `aria-label`, `aria-labelledby` | Form fields |
| `getByPlaceholder(text)` | `placeholder` | Inputs without a label (fix the app, though) |
| `getByText(text)` | Visible text | Non-interactive content: messages, paragraphs |
| `getByAltText(text)` | `alt` | Images |
| `getByTitle(text)` | `title` | Elements identified by a title attribute |
| `getByTestId(id)` | `data-testid` | When nothing user-visible is stable |
| `locator(css or xpath)` | Selectors | Last resort |

The top of the table tests **what the user perceives**. A user does not know your button
has `class="btn btn-primary"` — they know it says "Sign in". A test written that way
survives refactors, and fails only when something a user would notice changes.

`getByRole` has a bonus: it only works if the page is accessible. If you cannot find a
control by role and name, a screen-reader user probably cannot either.

## Name matching

```ts
page.getByRole('button', { name: 'load' })                // 2 — "Load data" AND "Download report"
page.getByRole('button', { name: 'load', exact: true })   // 0
page.getByRole('button', { name: 'Load data', exact: true }) // 1
page.getByText(/^Current time:/)                          // regex: full control
```

By default, `name` and text matching are **case-insensitive substrings**, with whitespace
normalised. That caught this tutorial out: the first draft expected `'load'` to match
one button, and found two. Use `exact: true` or a regex when a substring is ambiguous.

## Useful roles

| Role | HTML |
|---|---|
| `button` | `<button>`, `<input type=submit>` |
| `link` | `<a href>` |
| `textbox` | `<input type=text/password/email>`, `<textarea>` |
| `checkbox`, `radio` | `<input type=checkbox/radio>` |
| `combobox` | `<select>` |
| `heading` | `<h1>`–`<h6>` — filter with `{ level: 2 }` |
| `list`, `listitem` | `<ul>`/`<ol>`, `<li>` |
| `table`, `row`, `cell`, `columnheader` | Table parts |
| `navigation`, `main`, `dialog`, `alert`, `status`, `group` | Landmarks and live regions |

Other `getByRole` options: `checked`, `disabled`, `expanded`, `pressed`, `selected`,
`level`, `includeHidden`.

## Chaining and filtering

Locators chain: each step searches **inside** the previous result.

```ts
const bobRow = page.getByRole('table').getByRole('row').filter({ hasText: 'Bob' });
await bobRow.getByRole('button', { name: 'Edit' }).click();
```

| Filter | Keeps elements that… |
|---|---|
| `filter({ hasText: 'x' })` | contain the text anywhere inside |
| `filter({ hasNotText: 'x' })` | do not |
| `filter({ has: locator })` | contain a matching descendant |
| `filter({ hasNot: locator })` | do not |
| `filter({ visible: true })` | are visible |

```ts
rows.filter({ has: page.getByRole('cell', { name: 'Admin' }) })   // the Admin row
rows.filter({ hasNot: page.getByRole('button') })                  // the header row
```

Combining locators:

```ts
a.or(b)     // matches either — e.g. "a dialog OR the dashboard"
a.and(b)    // both conditions on the same element
```

## Position: `first()`, `last()`, `nth(i)`

They work, but they encode **layout**, and layout changes. Prefer filtering by content.
`nth` is fine when order is the thing under test.

## Strictness

```ts
await page.getByRole('button', { name: 'Edit' }).click();
// Error: strict mode violation: getByRole('button', { name: 'Edit' }) resolved to 3 elements
```

An **action** on a locator that matches more than one element fails. Playwright will not
guess. Assertions like `toHaveCount` and `toHaveText([...])` are fine with many.

## Shadow DOM and iframes

- **Open shadow DOM is pierced automatically** — the `<user-card>` test needs nothing
  special. (XPath does not pierce shadow roots.)
- **Iframes are not** — use `frameLocator` ([11](../11-browser-features/)).

## Finding locators without guessing

- `npx playwright codegen http://localhost:3100` — click around, get locators.
- UI mode (`--ui`) and the VS Code extension have a **pick locator** button.
- The HTML report and trace viewer show the locator for every step.

These tools generate the preferred `getByRole` style by default.

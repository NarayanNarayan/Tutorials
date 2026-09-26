# 01 — Your first test

File: [`first.spec.ts`](first.spec.ts)

---

## Anatomy

```ts
import { test, expect } from '@playwright/test';

test('home page links to the todo list', async ({ page }) => {
  await page.goto('/');
  await page.getByRole('link', { name: 'Manage your todos' }).click();
  await expect(page).toHaveURL('/todos');
  await expect(page.getByRole('heading', { level: 1 })).toHaveText('Todos');
});
```

| Piece | Meaning |
|---|---|
| `test(title, fn)` | Declares a test. The title must be unique within its file. |
| `async ({ page }) =>` | The function receives **fixtures** by destructuring. You ask for what you need. |
| `page` | A fresh browser tab, inside a fresh browser context. |
| `page.goto('/')` | Relative to `use.baseURL` in the config. |
| `page.getByRole(...)` | A **locator** — a recipe for finding an element, not the element itself ([02](../02-locators/)). |
| `.click()` | An **action**. Waits for the element to be clickable first ([05](../05-auto-waiting/)). |
| `await expect(...).toHaveURL(...)` | A **web-first assertion**. Retries until it passes or times out ([04](../04-assertions/)). |

**Every Playwright call that touches the browser returns a promise. `await` all of them.**
A missing `await` is the most common beginner bug: the test races ahead, and either
fails confusingly or — worse — passes without checking anything. The
`@typescript-eslint/no-floating-promises` lint rule catches it.

## Isolation

```ts
test('adding a todo shows it in the list', async ({ page }) => { /* adds "Buy milk" */ });

test('tests are isolated from each other', async ({ page }) => {
  await page.goto('/todos');
  await expect(page.getByTestId('todo-list').getByRole('listitem')).toHaveCount(2);
});
```

The second test does not see "Buy milk". Each test gets a new **browser context** — the
equivalent of a brand-new incognito profile: no cookies, no localStorage, no cache. It
costs milliseconds, not the second or more that launching a browser would.

Isolation is why you can run tests in any order and in parallel. It is also why
you should never write a test that relies on another test having run first.

## Grouping

```ts
test.describe('navigation', () => {
  test('header marks the current page', async ({ page }) => { ... });
});
```

`describe` blocks group tests, scope hooks and configuration
([06](../06-fixtures-and-hooks/), [13](../13-configuration/)), and prefix titles in reports:
`navigation › header marks the current page`.

## Run it

```bash
npx playwright test 01-first-test
npx playwright test 01-first-test --headed        # watch it
npx playwright test 01-first-test --ui            # or explore it
```

## A gotcha, already in this file

```ts
await expect(page.getByTestId('todo-list').getByRole('listitem')).toContainText([
  'Read the Playwright docs', 'Write a first test', 'Buy milk',
]);
```

The first draft used `toHaveText` and failed with:

```
-   "Buy milk",
+   "Buy milkDelete",
```

Each `<li>` contains its title *and* a "Delete" button, and `toHaveText` compares the
element's whole text. `toContainText` with an array checks each element contains the
corresponding string. Knowing exactly what text an element holds is half of writing good
assertions — the error diff shows you.

# 07 — Page objects

Files: [`pages/TodoPage.ts`](pages/TodoPage.ts), [`pages/LoginPage.ts`](pages/LoginPage.ts),
[`pom.fixtures.ts`](pom.fixtures.ts), [`pom.spec.ts`](pom.spec.ts)

When twenty tests all say `page.getByLabel('New todo').fill(...); ...press('Enter')`, a
label change breaks twenty tests. A **page object** puts that knowledge in one place.

---

## The class

```ts
export class TodoPage {
  readonly newTodo: Locator;
  readonly items: Locator;
  readonly count: Locator;

  constructor(readonly page: Page) {
    this.newTodo = page.getByLabel('New todo');
    this.items = page.getByTestId('todo-list').getByRole('listitem');
    this.count = page.getByTestId('todo-count');
  }

  async add(...titles: string[]) {
    for (const title of titles) {
      await this.newTodo.fill(title);
      await this.newTodo.press('Enter');
      await expect(this.item(title)).toBeVisible();
    }
  }

  item(title: string) { return this.items.filter({ hasText: title }); }
  async toggle(title: string) { await this.page.getByRole('checkbox', { name: `Toggle ${title}` }).click(); }
}
```

Guidelines:

- **Locators as fields.** Creating them in the constructor is free — locators are lazy.
- **Methods are user intents** — `add`, `toggle`, `show('Active')` — not DOM operations.
- **Expose locators; mostly keep assertions in tests.** The test should say what it is
  checking. Small helpers like `expectTitles` are fine when the same check recurs.
- **`add` waits for its own result**, so the next line of the test starts from a settled
  page. That removes a class of races from every caller.
- **No inheritance hierarchies** unless pages genuinely share structure. Components
  (a header, a date picker) can be their own small classes, composed in.

Assign locators in the constructor body, not as field initialisers that read
`this.page` — with ES2022 class-field semantics, initialisers can run before the
parameter property is set.

## Delivered as fixtures

```ts
export const test = base.extend<{ todoPage: TodoPage; loginPage: LoginPage }>({
  todoPage: async ({ page }, use) => {
    const todoPage = new TodoPage(page);
    await todoPage.goto();
    await use(todoPage);
  },
});
```

Tests then read as a description of behaviour:

```ts
test('add, complete and filter', async ({ todoPage }) => {
  await todoPage.add('Buy milk', 'Walk the dog');
  await todoPage.toggle('Buy milk');
  await todoPage.show('Active');
  await todoPage.expectTitles(['Write a first test', 'Walk the dog']);
});
```

## When not to bother

Page objects are an indirection. For a handful of tests, or a page tested in one place,
plain locators in the test are clearer. Extract when duplication starts to hurt, not
before.

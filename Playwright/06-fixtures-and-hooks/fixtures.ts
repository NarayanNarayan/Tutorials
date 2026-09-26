// Custom fixtures. Import `test` and `expect` from here instead of '@playwright/test'.
import { test as base, expect, type Page } from '@playwright/test';

type Todo = { id: number; title: string; done: boolean };

type Fixtures = {
  /** A page already open on /todos with the list loaded. */
  todoPage: Page;
  /** Creates todos through the API, sharing the page's session. */
  createTodo: (title: string) => Promise<Todo>;
  /** An option: override per file or per project with test.use({ userName: ... }). */
  userName: string;
};

type WorkerFixtures = {
  /** Computed once per worker, shared by every test in it. */
  workerTag: string;
};

export const test = base.extend<Fixtures, WorkerFixtures>({
  // An option fixture: [defaultValue, { option: true }].
  userName: ['demo', { option: true }],

  todoPage: async ({ page }, use) => {
    // --- setup ---
    await page.goto('/todos');
    await expect(page.getByText('Loading todos…')).toBeHidden();
    // --- hand it to the test ---
    await use(page);
    // --- teardown (runs even if the test failed) ---
  },

  createTodo: async ({ page }, use) => {
    const created: Todo[] = [];
    // page.request shares cookies with the page, so todos land in the same session.
    await use(async (title) => {
      const res = await page.request.post('/api/todos', { data: { title } });
      expect(res.status()).toBe(201);
      const todo = (await res.json()) as Todo;
      created.push(todo);
      return todo;
    });
    // Teardown: remove whatever this test created.
    for (const t of created) await page.request.delete(`/api/todos/${t.id}`);
  },

  workerTag: [async ({}, use, workerInfo) => {
    await use(`worker-${workerInfo.workerIndex}`);
  }, { scope: 'worker' }],
});

export { expect };

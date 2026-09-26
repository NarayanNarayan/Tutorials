import { test, expect } from './fixtures';

test('a fixture that prepares the page', async ({ todoPage }) => {
  await expect(todoPage.getByTestId('todo-list').getByRole('listitem')).toHaveCount(2);
});

test('a fixture that creates data and cleans it up', async ({ todoPage, createTodo }) => {
  await createTodo('Made by a fixture');
  await createTodo('And another');
  await todoPage.reload();
  await expect(todoPage.getByTestId('todo-list').getByRole('listitem')).toHaveCount(4);
});

test('fixtures are lazy — only the ones you ask for are set up', async ({ page }) => {
  // No todoPage here, so no navigation happened.
  expect(page.url()).toBe('about:blank');
});

test('option fixtures have defaults ...', async ({ userName }) => {
  expect(userName).toBe('demo');
});

test.describe('... which test.use overrides', () => {
  test.use({ userName: 'admin' });

  test('overridden', async ({ userName }) => {
    expect(userName).toBe('admin');
  });
});

test('worker fixtures are shared across the worker', async ({ workerTag }) => {
  expect(workerTag).toMatch(/^worker-\d+$/);
});

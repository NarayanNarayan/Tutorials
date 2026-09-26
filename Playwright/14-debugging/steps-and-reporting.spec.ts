// Making failures easy to understand: steps, attachments, and useful messages.
// The debugging *tools* (UI mode, inspector, trace viewer) are in the README.
import { test, expect } from '@playwright/test';

test('test.step groups actions in the report and trace', async ({ page }) => {
  await test.step('open the todo list', async () => {
    await page.goto('/todos');
  });

  const title = await test.step('add a todo', async () => {
    await page.getByLabel('New todo').fill('Stepped');
    await page.getByLabel('New todo').press('Enter');
    return 'Stepped';                                        // steps can return values
  });

  await test.step('complete it', async () => {
    await page.getByRole('checkbox', { name: `Toggle ${title}` }).check();
    await expect(page.getByTestId('todo-count')).toHaveText('1 item left');
  });
});

test('box: hide a helper step’s internals from the error location', async ({ page }) => {
  // With box: true, a failure inside is reported at the step call, not deep in a helper.
  const openTodos = () => test.step('open todos', async () => {
    await page.goto('/todos');
    await expect(page.getByRole('heading', { name: 'Todos' })).toBeVisible();
  }, { box: true });

  await openTodos();
});

test('attach anything to the report', async ({ page }, testInfo) => {
  await page.goto('/todos');
  const todos = await (await page.request.get('/api/todos')).json();
  await testInfo.attach('todos.json', {
    body: JSON.stringify(todos, null, 2),
    contentType: 'application/json',
  });
});

test('custom assertion messages make failures self-explanatory', async ({ page }) => {
  await page.goto('/todos');
  await expect(page.getByTestId('todo-list').getByRole('listitem'), 'the seed data should have 2 todos')
    .toHaveCount(2);
});

test('page.pause() opens the inspector — remove before committing', async ({ page }) => {
  await page.goto('/');
  // await page.pause();            // run with --headed or --debug to stop here
});

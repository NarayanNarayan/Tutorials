import { test, expect } from './pom.fixtures';

test.describe('todos', () => {
  test('add, complete and filter', async ({ todoPage }) => {
    await todoPage.add('Buy milk', 'Walk the dog');
    await todoPage.toggle('Buy milk');

    await todoPage.show('Active');
    await todoPage.expectTitles(['Write a first test', 'Walk the dog']);

    await todoPage.show('Completed');
    await todoPage.expectTitles(['Read the Playwright docs', 'Buy milk']);

    await expect(todoPage.count).toHaveText('2 items left');
  });

  test('delete and clear completed', async ({ todoPage }) => {
    await todoPage.remove('Write a first test');
    await todoPage.expectTitles(['Read the Playwright docs']);

    await todoPage.clearCompleted();
    await expect(todoPage.items).toHaveCount(0);
    await expect(todoPage.count).toHaveText('0 items left');
  });

  test('state survives a reload — it lives on the server', async ({ todoPage }) => {
    await todoPage.add('Persisted');
    await todoPage.page.reload();
    await expect(todoPage.item('Persisted')).toBeVisible();
  });
});

test.describe('login', () => {
  test('valid credentials land on the dashboard', async ({ loginPage, page }) => {
    await loginPage.login('demo', 'secret');
    await expect(page).toHaveURL('/dashboard');
    await expect(page.getByText('Welcome back, demo!')).toBeVisible();
  });

  test('wrong password shows an error', async ({ loginPage }) => {
    await loginPage.login('demo', 'nope');
    await loginPage.expectError('Invalid username or password');
  });

  test('empty form is rejected client-side', async ({ loginPage }) => {
    await loginPage.submit.click();
    await loginPage.expectError('Username and password are required');
  });
});

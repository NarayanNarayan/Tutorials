// Page objects delivered as fixtures: tests ask for `todoPage` and get one ready to use.
import { test as base } from '@playwright/test';
import { TodoPage } from './pages/TodoPage';
import { LoginPage } from './pages/LoginPage';

export const test = base.extend<{ todoPage: TodoPage; loginPage: LoginPage }>({
  todoPage: async ({ page }, use) => {
    const todoPage = new TodoPage(page);
    await todoPage.goto();
    await use(todoPage);
  },
  loginPage: async ({ page }, use) => {
    const loginPage = new LoginPage(page);
    await loginPage.goto();
    await use(loginPage);
  },
});

export { expect } from '@playwright/test';

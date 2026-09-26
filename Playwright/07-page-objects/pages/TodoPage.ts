import { expect, type Locator, type Page } from '@playwright/test';

/**
 * Page object for /todos.
 *
 * Locators are defined once, as readonly fields. Methods describe what a *user*
 * does ("add a todo"), not how ("fill #new-todo, click Add").
 */
export class TodoPage {
  readonly newTodo: Locator;
  readonly items: Locator;
  readonly count: Locator;
  readonly error: Locator;

  constructor(readonly page: Page) {
    this.newTodo = page.getByLabel('New todo');
    this.items = page.getByTestId('todo-list').getByRole('listitem');
    this.count = page.getByTestId('todo-count');
    this.error = page.locator('#todo-error');
  }

  async goto() {
    await this.page.goto('/todos');
    await expect(this.page.getByText('Loading todos…')).toBeHidden();
  }

  async add(...titles: string[]) {
    for (const title of titles) {
      await this.newTodo.fill(title);
      await this.newTodo.press('Enter');
      await expect(this.item(title)).toBeVisible();
    }
  }

  item(title: string): Locator {
    return this.items.filter({ hasText: title });
  }

  async toggle(title: string) {
    await this.page.getByRole('checkbox', { name: `Toggle ${title}` }).click();
  }

  async remove(title: string) {
    await this.page.getByRole('button', { name: `Delete ${title}` }).click();
  }

  async show(filter: 'All' | 'Active' | 'Completed') {
    await this.page.getByRole('group', { name: 'Filter' }).getByRole('button', { name: filter }).click();
  }

  async clearCompleted() {
    await this.page.getByRole('button', { name: 'Clear completed' }).click();
  }

  /** Custom assertion helper: the visible titles, in order. */
  async expectTitles(titles: string[]) {
    await expect(this.items.locator('span')).toHaveText(titles);
  }
}

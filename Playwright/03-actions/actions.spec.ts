// Actions: everything a user can do with a mouse and keyboard.
import { test, expect } from '@playwright/test';
import path from 'node:path';

test.beforeEach(async ({ page }) => {
  await page.goto('/playground');
});

test('fill, select, check — a complete form', async ({ page }) => {
  await page.getByLabel('Full name').fill('Ada Lovelace');       // clears, then types
  await page.getByLabel('Country').selectOption('uk');           // by value ...
  await page.getByLabel('Country').selectOption({ label: 'India' }); // ... or by label
  await page.getByRole('radio', { name: 'Pro' }).check();
  await page.getByLabel('Notes').fill('Line one\nLine two');
  await page.getByLabel('Start date').fill('2026-10-01');        // date inputs take ISO

  const submit = page.getByRole('button', { name: 'Submit' });
  await expect(submit).toBeDisabled();
  await page.getByLabel('I accept the terms').check();
  await expect(submit).toBeEnabled();
  await submit.click();

  await expect(page.locator('#form-result')).toHaveText('Submitted: Ada Lovelace / in / pro / 2026-10-01');
});

test('setChecked and uncheck', async ({ page }) => {
  const terms = page.getByLabel('I accept the terms');
  await terms.setChecked(true);
  await expect(terms).toBeChecked();
  await terms.uncheck();
  await expect(terms).not.toBeChecked();
});

test('clear and pressSequentially', async ({ page }) => {
  const name = page.getByLabel('Full name');
  await name.fill('temp');
  await name.clear();
  // Types one key at a time, firing every keydown/keyup — for inputs that react per keystroke.
  await name.pressSequentially('Grace', { delay: 20 });
  await expect(name).toHaveValue('Grace');
});

test('keyboard: press, shortcuts and modifiers', async ({ page }) => {
  const keys = page.getByLabel('Press keys here');
  await keys.press('Enter');
  await expect(page.locator('#last-key')).toHaveText('Enter');

  await keys.press('Shift+A');
  await expect(page.locator('#last-key')).toHaveText('Shift+A');

  // `ControlOrMeta` is Ctrl on Windows/Linux and Cmd on macOS.
  await keys.fill('select me');
  await keys.press('ControlOrMeta+a');
  await keys.press('Backspace');
  await expect(keys).toHaveValue('');
});

test('mouse: hover, double-click, right-click', async ({ page }) => {
  await page.getByRole('button', { name: 'Hover me' }).hover();
  await expect(page.getByRole('tooltip')).toBeVisible();

  await page.getByRole('button', { name: 'Double-click me' }).dblclick();
  await expect(page.locator('#dbl-result')).toHaveText('Double-clicked');

  await page.getByRole('button', { name: 'Right-click me' }).click({ button: 'right' });
  await expect(page.locator('#ctx-result')).toHaveText('Context menu');
});

test('drag and drop', async ({ page }) => {
  await page.getByText('Card A').dragTo(page.getByRole('list', { name: 'Done' }));
  await expect(page.getByRole('list', { name: 'Done' })).toContainText('Card A');
  await expect(page.getByRole('list', { name: 'Backlog' })).not.toContainText('Card A');
});

test('upload files — from disk or from memory', async ({ page }) => {
  const upload = page.getByLabel('Attachment');

  await upload.setInputFiles(path.join(import.meta.dirname, 'fixtures', 'notes.txt'));
  await expect(page.getByRole('list', { name: 'Selected files' })).toHaveText('notes.txt (24 bytes)');

  // No file on disk needed: build one in memory.
  await upload.setInputFiles([
    { name: 'a.csv', mimeType: 'text/csv', buffer: Buffer.from('x,y\n1,2\n') },
    { name: 'b.json', mimeType: 'application/json', buffer: Buffer.from('{}') },
  ]);
  await expect(page.getByRole('list', { name: 'Selected files' }).getByRole('listitem'))
    .toHaveText(['a.csv (8 bytes)', 'b.json (2 bytes)']);

  await upload.setInputFiles([]);                                   // clear the selection
  await expect(page.getByRole('list', { name: 'Selected files' }).getByRole('listitem')).toHaveCount(0);
});

test('downloads', async ({ page }) => {
  // Start waiting *before* the click that triggers it — never after.
  const downloadPromise = page.waitForEvent('download');
  await page.getByRole('button', { name: 'Download report' }).click();
  const download = await downloadPromise;

  expect(download.suggestedFilename()).toBe('report.csv');
  const file = test.info().outputPath('report.csv');
  await download.saveAs(file);
  const { readFile } = await import('node:fs/promises');
  expect(await readFile(file, 'utf8')).toContain('Write a first test');
});

test('focus and blur', async ({ page }) => {
  const name = page.getByLabel('Full name');
  await name.focus();
  await expect(name).toBeFocused();
  await name.blur();
  await expect(name).not.toBeFocused();
});

test('scrolling is automatic — but can be explicit', async ({ page }) => {
  // Actions scroll their target into view; you rarely need this.
  const env = page.getByRole('heading', { name: 'Environment' });
  await env.scrollIntoViewIfNeeded();
  await expect(env).toBeInViewport();
});

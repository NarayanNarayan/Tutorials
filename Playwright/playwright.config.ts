import { defineConfig, devices } from '@playwright/test';

// Every section's *.spec.ts runs against the bundled sample app (app/server.mjs),
// which Playwright starts for you — see `webServer` below.
//
//   npx playwright test                         all sections, Chromium
//   npx playwright test 02-locators             one section
//   ALL_BROWSERS=1 npx playwright test          add Firefox and WebKit
//   npm run test:visual                         screenshot tests (section 12)
//
// Section 13 walks through every option used here.

const PORT = Number(process.env.PORT ?? 3100);

export default defineConfig({
  testDir: '.',
  testMatch: /\d\d-.*\/.*\.spec\.ts/,

  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 2 : 0,
  workers: process.env.CI ? 1 : undefined,
  timeout: 30_000,
  expect: { timeout: 5_000 },

  reporter: process.env.CI ? [['github'], ['html', { open: 'never' }]] : [['list'], ['html', { open: 'never' }]],

  // Screenshot tests are platform-specific; they only run when asked for (section 12).
  grepInvert: process.env.VISUAL ? undefined : /@visual/,

  use: {
    baseURL: `http://localhost:${PORT}`,
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
    testIdAttribute: 'data-testid',
  },

  projects: [
    // Logs in once and saves the session; see 10-authentication.
    { name: 'setup', testMatch: /.*\.setup\.ts/ },

    { name: 'chromium', use: { ...devices['Desktop Chrome'] }, dependencies: ['setup'] },

    ...(process.env.ALL_BROWSERS
      ? [
          { name: 'firefox', use: { ...devices['Desktop Firefox'] }, dependencies: ['setup'] },
          { name: 'webkit', use: { ...devices['Desktop Safari'] }, dependencies: ['setup'] },
        ]
      : []),
  ],

  webServer: {
    command: 'node app/server.mjs',
    url: `http://localhost:${PORT}/api/todos`,
    reuseExistingServer: !process.env.CI,
    env: { PORT: String(PORT) },
  },
});

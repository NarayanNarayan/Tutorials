# 00 — Setup

---

## Requirements

- **Node.js 20 or newer** (`node -v`). Written against Node 24.
- About 500 MB of disk for the three browsers, or ~250 MB for Chromium alone.

## Install

```bash
cd Playwright
npm install                                   # @playwright/test, TypeScript
npx playwright install chromium               # downloads a matching browser build
npx playwright install firefox webkit         # optional: the other two engines
```

Playwright does **not** use the Chrome you have installed. Each Playwright version pins
exact browser builds and downloads them to a shared cache
(`%LOCALAPPDATA%\ms-playwright` on Windows, `~/.cache/ms-playwright` on Linux,
`~/Library/Caches/ms-playwright` on macOS). Upgrading `@playwright/test` means running
`npx playwright install` again.

On a fresh Linux machine or container you also need system libraries:

```bash
npx playwright install --with-deps chromium
```

## Verify

```bash
npx playwright test 00-setup
```

```
Running 3 tests using 2 workers
  3 passed (1.9s)
```

Three, not two: the `setup` project from [section 10](../10-authentication/) runs first
as a dependency. That is expected.

## Starting a project of your own

This tutorial is already set up. For a new project, the scaffolder writes a config, an
example test and (optionally) a GitHub Actions workflow:

```bash
npm init playwright@latest
```

---

## Project layout

```
Playwright/
├── app/                    the sample app (server.mjs + public/)
├── playwright.config.ts    one config for every section
├── package.json            scripts: test, test:ui, test:visual, report, codegen
├── tsconfig.json           only for `npm run typecheck` — Playwright compiles TS itself
├── 00-setup/ … 16-reference/
│   ├── README.md           the lesson
│   └── *.spec.ts           the runnable examples
└── playwright/.auth/       saved login sessions (git-ignored; created by section 10)
```

Output directories, all git-ignored:

| Directory | Contains |
|---|---|
| `test-results/` | Per-test artifacts from the last run: failure screenshots, videos, traces |
| `playwright-report/` | The HTML report (`npx playwright show-report`) |

## The config in one paragraph

[`playwright.config.ts`](../playwright.config.ts) matches every `NN-*/**/*.spec.ts`,
points `baseURL` at `http://localhost:3100`, and uses `webServer` to start
`node app/server.mjs` before the tests (or reuse one already running). Traces are kept
on first retry, screenshots and videos on failure. [Section 13](../13-configuration/)
goes through every option.

## Running tests

| Command | Does |
|---|---|
| `npx playwright test` | Everything, headless |
| `npx playwright test 04-assertions` | Files whose path matches the argument |
| `npx playwright test assertions.spec.ts:57` | The test on line 57 |
| `npx playwright test -g "soft"` | Tests whose title matches |
| `npx playwright test --headed` | Watch the browser |
| `npx playwright test --ui` | UI mode: pick, run, watch, time-travel |
| `npx playwright test --debug` | Step through with the inspector |
| `npx playwright test --project=firefox` | One project (needs `ALL_BROWSERS=1`) |
| `npx playwright test --last-failed` | Only what failed last time |
| `npx playwright show-report` | Open the HTML report |

## Editor support

The **Playwright Test for VS Code** extension (`ms-playwright.playwright`) adds run/debug
buttons next to each test, a live locator picker, and a "record at cursor" mode. It reads
the same config file, so everything here works from the editor too.

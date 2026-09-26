# Playwright Tutorial

A complete, hands-on tutorial for **Playwright Test** — Microsoft's end-to-end testing
framework for the web. Every example is a real, passing test that runs against a small
sample app bundled with the tutorial. Nothing touches the internet.

Playwright drives real Chromium, Firefox and WebKit browsers through one API. What sets
it apart from older tools is that it **waits for you**: actions wait until an element is
actionable, and assertions retry until the page catches up. Most flaky-test problems
disappear by default — the tutorial shows the few that don't, and how to avoid them.

---

## What you can do with it

- Drive a real browser like a user: click, type, upload, drag, handle dialogs and tabs.
- Assert on what the user sees, with assertions that retry instead of racing the page.
- Mock, modify or block any network request — test error and empty states on demand.
- Test HTTP APIs directly, and mix API setup with UI checks in one test.
- Log in once and reuse the session across hundreds of tests.
- Emulate phones, locales, timezones, dark mode, geolocation, offline — and control time.
- Record a trace of a failed CI run and step through it afterwards, DOM snapshot by snapshot.

---

## Learning path

| # | Section | What you learn |
|---|---|---|
| 00 | [Setup](00-setup/) | Install, run the suite, project layout, the sample app |
| 01 | [First test](01-first-test/) | Anatomy of a test, `page`, isolation, `describe` |
| 02 | [Locators](02-locators/) | `getByRole` and friends, chaining, filtering, strictness |
| 03 | [Actions](03-actions/) | Fill, click, keyboard, mouse, drag, upload, download |
| 04 | [Assertions](04-assertions/) | Web-first vs generic, soft, `poll`, `toPass` |
| 05 | [Auto-waiting](05-auto-waiting/) | Actionability checks, and the few explicit waits you need |
| 06 | [Fixtures & hooks](06-fixtures-and-hooks/) | Built-in fixtures, custom fixtures, option and worker fixtures |
| 07 | [Page objects](07-page-objects/) | The Page Object Model, delivered as fixtures |
| 08 | [Network](08-network/) | `route`, mocking, modifying, observing, HAR replay |
| 09 | [API testing](09-api-testing/) | The `request` fixture, CRUD, mixing API and UI |
| 10 | [Authentication](10-authentication/) | Setup projects, `storageState`, multiple users |
| 11 | [Browser features](11-browser-features/) | Dialogs, tabs, iframes, `evaluate`, emulation, clock |
| 12 | [Snapshots](12-snapshots/) | ARIA snapshots, visual comparisons |
| 13 | [Configuration](13-configuration/) | The config file, projects, tags, annotations, parallelism |
| 14 | [Debugging](14-debugging/) | UI mode, inspector, trace viewer, codegen, steps |
| 15 | [CI](15-ci/) | GitHub Actions, Docker, sharding, reports |
| 16 | [Reference](16-reference/) | Cheat sheet, troubleshooting, glossary |

Short on time: **00 → 01 → 02 → 04 → 05**. Locators and auto-waiting are the two ideas
everything else is built on.

---

## Quick start

```bash
cd Playwright
npm install
npx playwright install chromium        # once; add firefox webkit for cross-browser
npx playwright test                    # whole tutorial, headless Chromium
npx playwright test 02-locators        # one section
npx playwright test --ui               # interactive UI mode — the best way to explore
npx playwright show-report             # HTML report of the last run
```

The config starts the sample app for you. To poke at it in a browser yourself:

```bash
npm run app                            # http://localhost:3100
```

---

## The sample app

"Acme Tasks" lives in [`app/`](app/) — one dependency-free Node server and a handful of
static pages. Every section tests against it.

| Page | Contains |
|---|---|
| `/` | Home page with links and the shared nav header |
| `/login` | Login form — `demo` / `secret` or `admin` / `admin123` |
| `/dashboard` | Requires login; redirects to `/login` otherwise |
| `/todos` | Todo list backed by a REST API: add, toggle, delete, filter |
| `/playground` | One of every awkward widget: selects, radios, dates, hover, drag and drop, uploads, downloads, dialogs, a new-tab link, an iframe, shadow DOM, a table, timers |

| API | |
|---|---|
| `GET /api/todos` · `POST /api/todos` | List / create (`{ title }`) |
| `PATCH /api/todos/:id` · `DELETE /api/todos/:id` | Update / delete |
| `POST /api/login` · `POST /api/logout` · `GET /api/me` | Session auth |
| `GET /api/slow?ms=1500` | Deliberately slow response |

**State is per session cookie.** Each test gets a fresh browser context, so a fresh
cookie, so its own todo list — which is why the whole suite can run fully parallel with
no cleanup. Real apps rarely give you this for free; [section 06](06-fixtures-and-hooks/)
and [section 10](10-authentication/) cover what to do when they don't.

---

## Conventions

- Each section folder has a `README.md` (the lesson) and one or more `*.spec.ts` files
  (the runnable examples). Read the README, then run and edit the spec.
- Every code sample in a README is taken from, or matches, a passing test.
- Tests import from `@playwright/test`, except where a section defines its own fixtures.
- Screenshot tests are tagged `@visual` and skipped unless you run `npm run test:visual` —
  see [section 12](12-snapshots/) for why.

## Version note

Written against **Playwright 1.63** and Node 24, on Windows. The whole suite — 135 tests
on Chromium, 402 across Chromium, Firefox and WebKit — passes, and was run five times over
without a flaky result.

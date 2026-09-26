# 15 — Continuous integration

File: [`playwright.yml`](playwright.yml) — an example GitHub Actions workflow

---

## What changes in CI

The config already switches behaviour on the `CI` environment variable, which GitHub
Actions, GitLab, Azure Pipelines, CircleCI and others set automatically:

| Setting | Locally | In CI | Why |
|---|---|---|---|
| `forbidOnly` | off | on | A committed `test.only` would silently skip the rest of the suite |
| `retries` | 0 | 2 | Absorb rare infrastructure hiccups; flaky tests are still reported as flaky |
| `workers` | half the cores | 1 | Conservative for small shared runners; raise on bigger ones |
| `reporter` | `list` + `html` | `github` + `html` | Inline PR annotations; a report to download |
| `webServer.reuseExistingServer` | yes | no | Always test a fresh build of the app |
| `trace` | `on-first-retry` | `on-first-retry` | Every retried failure comes with a trace |

## The minimum workflow

```yaml
- uses: actions/checkout@v4
- uses: actions/setup-node@v4
  with: { node-version: 24, cache: npm }
- run: npm ci
- run: npx playwright install --with-deps chromium
- run: npx playwright test
- uses: actions/upload-artifact@v4
  if: ${{ !cancelled() }}
  with: { name: playwright-report, path: playwright-report/ }
```

- `npm ci`, not `npm install` — exact versions from the lockfile.
- `--with-deps` installs the OS libraries the browsers need on a bare runner.
- Install **only the browsers you test**. All three add minutes and hundreds of MB.
- Upload the report **even when tests fail** (`!cancelled()`) — that is when you need it.
  Download it, unzip, and run `npx playwright show-report <folder>` to open the traces.

## Sharding

Split the suite across machines:

```bash
npx playwright test --shard=1/4
npx playwright test --shard=2/4
...
```

Each shard writes a `blob` report; a final job merges them into one HTML report with
`npx playwright merge-reports`. [`playwright.yml`](playwright.yml) shows the full
matrix + merge setup. With `fullyParallel: true`, shards are balanced per test rather
than per file.

## Docker

The official image has Node, the browsers and every system dependency baked in:

```bash
docker run --rm -it -v "$PWD:/work" -w /work --ipc=host \
  mcr.microsoft.com/playwright:v1.63.0-noble /bin/bash
# inside:
npm ci && npx playwright test
```

- **Pin the image tag to your `@playwright/test` version.** A mismatch means the
  browsers in the image are not the ones the library expects.
- `--ipc=host` stops Chromium running out of shared memory and crashing.
- The image is the answer to visual-test baselines ([12](../12-snapshots/)): generate
  and compare screenshots in the same image, locally and in CI, and they match.

```bash
# regenerate Linux baselines from Windows or macOS
docker run --rm -v "$PWD:/work" -w /work --ipc=host mcr.microsoft.com/playwright:v1.63.0-noble \
  bash -c "npm ci && VISUAL=1 npx playwright test --grep @visual --update-snapshots"
```

## Caching browsers

Browser downloads can be cached on `~/.cache/ms-playwright`, keyed on the Playwright
version. In practice `install --with-deps` still needs to run for the OS packages, and
the saving is modest; many teams skip the cache or use the Docker image instead.

## Keeping CI trustworthy

- **Treat "flaky" as failing.** Retries hide flakiness if nobody reads the report.
  `--fail-on-flaky-tests` makes it explicit.
- **Run the smoke subset on every push** (`--grep @smoke`), the full suite on PRs and main.
- **`--only-changed=origin/main`** runs only test files affected by a branch's changes —
  a fast pre-check, not a replacement for the full run.
- Keep secrets (test account passwords) in the CI secret store, read them via
  `process.env`, and never write them into traces you upload publicly.

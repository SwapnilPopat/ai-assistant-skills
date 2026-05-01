---
name: automation-architecture
description: Design a layered, scalable test-automation architecture covering tooling, test layers, environments, data, observability, and ownership. Use when building automation from scratch or rescuing a flaky, slow, or unmaintainable suite.
source: self
date_added: 2026-05-01
---

# Test Automation Architecture

A blueprint for an automation system that is **fast, deterministic, parallelizable, observable, and owned** — not a graveyard of brittle UI scripts.

## Stack Baseline (2026)

| Layer | Default |
| --- | --- |
| Unit | Vitest 3 / JUnit 5 / pytest 8 / Go test |
| Component | Storybook 8 + Vitest browser mode / React Testing Library |
| Contract | Pact 4.x, Spring Cloud Contract, Schemathesis 4 |
| Integration | Testcontainers 1.20+ (Java/Node/Go/.NET/Python), WireMock 3, LocalStack 4 |
| API E2E | RestAssured 5, Karate 1.5, Bruno, Playwright API, k6 for perf-functional |
| UI E2E | Playwright 1.50 (preferred), Cypress 14, WebdriverIO 9 |
| Mobile | Appium 2.x, Maestro 2 (preferred), XCUITest, Espresso |
| Visual | Chromatic, Percy, Playwright `toHaveScreenshot` (with masking) |
| Cloud grid | BrowserStack, Sauce Labs, LambdaTest, AWS Device Farm |
| Reporting | Allure 2 / 3, Currents, Argos, GitHub Actions Test Reporter |
| Tracing | OpenTelemetry — every test emits `traceparent` |

## When to Use

- Greenfield platform — choose the right shape from day one.
- Rescue mission — UI suite is 4 hours, 30% flaky, owned by no one.
- Polyglot org — multiple stacks need consistent automation contracts.
- Compliance — auditable evidence for every release.

## Architectural Principles

1. **Pyramid first, trophy if SPA-heavy.** Most tests at unit/component (fast, deterministic). API/integration above. UI E2E only for true user journeys (~5–10% of total).
2. **Tests own their data.** Each test creates and tears down its own fixtures via API or seeded factories — never shares mutable state.
3. **Environment parity via Testcontainers / ephemeral envs.** Real Postgres/Kafka/Redis, not in-memory mocks where they hide bugs.
4. **Hermetic & parallelizable.** No global state, no fixed ports, no `sleep()`. Every test runs in isolation across N workers.
5. **One source of truth for selectors.** `data-testid` for UI; OpenAPI for API; Protobuf for gRPC. Page-objects are screen contracts, not script repositories.
6. **Observable.** Trace IDs, screenshots, video, HAR, server logs attached automatically on failure.
7. **Owned.** Each suite has a `CODEOWNERS` entry; flake budget tracked per owner.
8. **Gated.** PR runs unit + component + contract + smoke E2E. Nightly runs full E2E + perf smoke. Release runs full perf + a11y + sec.

## Reference Topology

```
repo-root/
├─ apps/
│  └─ web/
│     └─ tests/
│        ├─ unit/             # Vitest
│        ├─ component/        # RTL + Vitest browser mode
│        └─ visual/           # Chromatic stories
├─ services/
│  └─ orders/
│     └─ test/
│        ├─ unit/             # JUnit 5
│        ├─ integration/      # Testcontainers (Postgres, Kafka)
│        ├─ contract/         # Pact provider verification
│        └─ component/        # Spring slice tests
├─ tests/
│  ├─ api-e2e/                # RestAssured / Bruno
│  ├─ ui-e2e/                 # Playwright projects per browser
│  ├─ perf/                   # k6 scenarios
│  └─ a11y/                   # Playwright + axe
└─ tooling/
   ├─ fixtures/               # data builders, API client
   ├─ docker/                 # docker-compose for local env
   └─ ci/                     # shared GHA workflows
```

## Code Skeletons

### Playwright project config (parallel, sharded, traced)

```ts
// playwright.config.ts
import { defineConfig, devices } from '@playwright/test';

export default defineConfig({
  testDir: 'tests/ui-e2e',
  fullyParallel: true,
  forbidOnly: !!process.env.CI,
  retries: process.env.CI ? 1 : 0,
  workers: process.env.CI ? 4 : undefined,
  reporter: [['list'], ['html', { open: 'never' }], ['blob']],
  use: {
    baseURL: process.env.BASE_URL,
    trace: 'on-first-retry',
    screenshot: 'only-on-failure',
    video: 'retain-on-failure',
    extraHTTPHeaders: { traceparent: process.env.TRACEPARENT ?? '' },
  },
  projects: [
    { name: 'chromium', use: { ...devices['Desktop Chrome'] } },
    { name: 'webkit',   use: { ...devices['Desktop Safari'] } },
    { name: 'mobile',   use: { ...devices['iPhone 15'] } },
  ],
});
```

### Test owns its data

```ts
test('refund within 30 days succeeds', async ({ apiClient, page }) => {
  const order = await apiClient.orders.create({ amount: 4200, items: 1 });
  await apiClient.orders.markPaid(order.id);
  await page.goto(`/orders/${order.id}`);
  await page.getByRole('button', { name: 'Refund' }).click();
  await expect(page.getByText('Refunded')).toBeVisible();
});
```

### Sharded GitHub Actions matrix

```yaml
strategy:
  fail-fast: false
  matrix:
    shard: [1, 2, 3, 4]
steps:
  - run: npx playwright test --shard=${{ matrix.shard }}/4
```

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Inverted pyramid (mostly UI E2E) | Push tests down: most logic in unit/component; UI only for journeys |
| Shared seed data across tests | Each test creates its own; use API, not UI, for setup |
| `sleep()` / fixed waits | Use auto-waiting locators or poll on real state |
| Selectors by CSS class / text | Use `data-testid` or roles; resilient to refactors |
| Single test user used everywhere | Per-test users via API factory; avoids race conditions |
| In-memory DB for "speed" | Use Testcontainers; in-memory hides real-DB bugs |
| Headless-only runs | Run headed locally + on PR debug to catch visual regressions |
| No retries vs. infinite retries | 1 retry on CI + flake quarantine + flake budget alert |
| Reports in CI logs only | Publish HTML/Allure artifacts + post summary to PR |

## Output Format (architecture brief)

```
Layers:
  unit (Vitest)            ~3500 tests   2m
  component (RTL)          ~600 tests    1m
  contract (Pact)          ~120          30s
  api-e2e (Bruno)          ~250          3m
  ui-e2e (Playwright)      ~80 journeys  6m (4 shards)
Environments:
  local: docker-compose; PR: ephemeral Helm preview; staging: full
Data:
  per-test factories via internal API; nightly DB reset
Observability:
  Allure + traces in Tempo; flake dashboard in Grafana
Ownership:
  CODEOWNERS per service; flake budget 1% per suite
Gates:
  PR: unit+component+contract+smoke; Nightly: full; Release: +perf+a11y+sec
```

## References

- Mike Cohn — *Succeeding with Agile* (test pyramid)
- Kent C. Dodds — Testing Trophy: <https://kentcdodds.com/blog/the-testing-trophy-and-testing-classifications>
- Testcontainers: <https://testcontainers.com/>
- Playwright docs — Best Practices: <https://playwright.dev/docs/best-practices>
- ThoughtWorks Tech Radar (test tooling): <https://www.thoughtworks.com/radar>
- Google Testing Blog — *Test Sizes*: <https://testing.googleblog.com/2010/12/test-sizes.html>

---
name: webapp-testing
description: End-to-end strategy for testing modern web apps — SPA + SSR + edge — covering rendering modes, auth, network, accessibility, performance, visual, and resilience. Use when standing up or modernizing web E2E testing.
source: self
date_added: 2026-05-01
---

# Web App Testing

Modern web apps span SSR/edge/SPA, streaming, hydration, RSC, service workers, and PWAs. This skill covers how to test all of that without re-creating production in your CI runner.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Frameworks targeted | Next 15 (App Router/RSC), Remix v3 / React Router 7, Nuxt 4, SvelteKit 2, Astro 5, Angular 20, Qwik 2 |
| E2E runner | Playwright 1.50 (Chromium, WebKit, Firefox; mobile emulation; trace viewer) |
| Component | Vitest 3 browser mode + Testing Library; Storybook 8 test runner |
| Visual | Chromatic, Argos, Playwright `toHaveScreenshot` |
| Accessibility | @axe-core/playwright, Pa11y CI |
| Perf budget | Lighthouse CI 0.14, WebPageTest API, INP/LCP/CLS thresholds |
| Network mock | Playwright `route` / MSW 2 (browser+node) |
| Auth | `storageState`, OAuth bot account, magic-link bypass via API |
| Browsers in CI | Chromium + WebKit + Firefox; Mobile Chrome + Mobile Safari emulation |

## When to Use

- SPA being migrated to SSR/RSC (Next, Remix).
- Adding edge rendering (Cloudflare/Vercel) where global state differs per region.
- New design system rollout — visual + a11y regression mandatory.
- App relies heavily on streaming, suspense, or service workers.

## Test Layers (target proportions)

| Layer | Examples | Share |
| --- | --- | --- |
| Unit | Pure utils, hooks, state machines | ~60% |
| Component | RTL, Storybook test runner | ~25% |
| API / Route handlers | Vitest + MSW or Playwright APIRequest | ~7% |
| Visual | Chromatic / Percy on stories | ~3% |
| E2E (real browser) | Critical user journeys | ~5% |

## Critical Recipes

### 1. Authenticated `storageState` (one login per worker)

```ts
// auth.setup.ts
import { test as setup } from '@playwright/test';
setup('login', async ({ page }) => {
  await page.goto('/login');
  await page.getByLabel('Email').fill(process.env.E2E_EMAIL!);
  await page.getByLabel('Password').fill(process.env.E2E_PASSWORD!);
  await page.getByRole('button', { name: 'Sign in' }).click();
  await page.context().storageState({ path: 'tests/.auth/user.json' });
});
```

```ts
// playwright.config.ts
projects: [
  { name: 'setup', testMatch: /auth\.setup\.ts/ },
  {
    name: 'chromium',
    dependencies: ['setup'],
    use: { ...devices['Desktop Chrome'], storageState: 'tests/.auth/user.json' },
  },
],
```

### 2. Mock the network with MSW (browser + node parity)

```ts
// handlers.ts
import { http, HttpResponse } from 'msw';
export const handlers = [
  http.get('/api/me', () => HttpResponse.json({ id: 'u1', name: 'Alex' })),
];
```

### 3. Streaming / RSC waits

```ts
test('product page hydrates streamed list', async ({ page }) => {
  await page.goto('/products');
  // Don't wait for networkidle — Suspense streams forever
  await expect(page.getByRole('listitem').first()).toBeVisible();
  await expect(page.getByRole('listitem')).toHaveCount(20);
});
```

### 4. Edge / locale matrix

```ts
for (const region of ['iad1', 'fra1', 'syd1']) {
  test(`pricing renders for region ${region}`, async ({ page }) => {
    await page.goto(`/pricing?__region=${region}`);
    await expect(page.getByTestId('currency')).not.toBeEmpty();
  });
}
```

### 5. a11y on every key page

```ts
import AxeBuilder from '@axe-core/playwright';
test('checkout has no a11y blockers', async ({ page }) => {
  await page.goto('/checkout');
  const r = await new AxeBuilder({ page }).withTags(['wcag22aa']).analyze();
  expect(r.violations.filter(v => ['serious','critical'].includes(v.impact!))).toEqual([]);
});
```

### 6. Visual regression on Storybook

```yaml
- run: npx chromatic --exit-zero-on-changes --only-changed
```

### 7. Performance budget (Lighthouse CI)

```jsonc
// lighthouserc.json
{
  "ci": {
    "collect": { "url": ["http://localhost:3000/", "http://localhost:3000/pdp/abc"] },
    "assert": {
      "assertions": {
        "categories:performance": ["error", { "minScore": 0.9 }],
        "first-contentful-paint": ["error", { "maxNumericValue": 1500 }],
        "largest-contentful-paint": ["error", { "maxNumericValue": 2500 }],
        "interactive": ["error", { "maxNumericValue": 3000 }]
      }
    }
  }
}
```

## Browser & Device Coverage

| Tier | Browsers / Devices | Frequency |
| --- | --- | --- |
| Smoke | Chromium desktop | every PR |
| Standard | Chromium, WebKit, Firefox + Mobile Chrome + Mobile Safari emulation | nightly |
| Real device | iPhone 15 (BrowserStack), Pixel 9 | weekly + release |
| Legacy | Last-2 Safari, Last-2 Edge | release |

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| `waitForNavigation` / `networkidle` in SPA | Use auto-waiting locator on real visible state |
| Logging in via UI in every test | `storageState` per worker |
| Test pollutes shared user data | Per-test user via API factory |
| Not testing WebKit | Run nightly; Safari quirks bite (date inputs, IndexedDB) |
| Service worker caching from prior test | New `context()` per test or unregister SW in setup |
| Visual diffs ignored | Treat as code review; no auto-update |
| Lighthouse run once on dev box | Run in CI on stable env, median of 3 runs |
| Hydration race detected as flake | Wait on a hydrated marker (data-hydrated) instead of `setTimeout` |

## Output Format (release smoke report)

```
Web E2E — release 2026.18
  Suites: 6 (auth, browse, cart, checkout, account, search)
  Browsers: chromium ✅  webkit ✅  firefox ✅  mobile-safari ✅  mobile-chrome ✅
  Wall clock: 7m48s (4 shards)
  a11y: 0 critical / 0 serious   ✅
  Visual: 3 changes (intentional, approved)
  Lighthouse: PDP perf 0.93 ✅, INP 168ms ✅, LCP 2.1s ✅
  Flake: 0 / 80 runs
```

## References

- Playwright docs: <https://playwright.dev/docs/intro>
- Web.dev — Core Web Vitals 2026: <https://web.dev/vitals/>
- Lighthouse CI: <https://github.com/GoogleChrome/lighthouse-ci>
- MSW 2: <https://mswjs.io/>
- Chromatic: <https://www.chromatic.com/>
- Next.js testing guide: <https://nextjs.org/docs/app/building-your-application/testing>

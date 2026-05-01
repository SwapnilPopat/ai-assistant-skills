---
name: frontend-performance
description: Diagnose and improve frontend performance against Core Web Vitals (LCP, INP, CLS) and runtime/bundle metrics. Use when triaging slow pages, setting performance budgets, or hardening apps for low-end devices and slow networks.
source: self
date_added: 2026-04-30
---

# Frontend Performance

Make pages fast on real users' devices and networks. Optimize the critical path; measure with field data, not just lab.

## When to Use

- Page is slow on a real device or in field metrics.
- Setting or enforcing performance budgets in CI.
- Migrating frameworks/bundlers and want to avoid regressions.
- Preparing for a launch where SEO/conversion depends on speed.

## Targets (mobile, p75)

| Metric | Good | Notes |
| --- | --- | --- |
| **LCP** | < 2.5s | Largest paint of hero content |
| **INP** | < 200ms | Replaces FID; worst interaction latency |
| **CLS** | < 0.1 | Cumulative layout shift |
| TTFB | < 0.8s | Server + network response |
| TBT (lab) | < 200ms | Proxy for INP in Lighthouse |
| JS transferred | < 170KB gzip on entry route | Adjust by app type |

## Measurement First

1. **Field data**: Chrome UX Report (CrUX), real-user monitoring (RUM) via `web-vitals` library, SpeedCurve, Vercel Analytics, Sentry Performance.
2. **Lab data**: Lighthouse CI with throttled mobile profile, WebPageTest filmstrips, Chrome DevTools Performance tab.
3. **Profile what users have**: median device is mid-tier Android on 4G — not your M-series MacBook.

Establish a baseline before changing anything; track per-route, not just home.

## LCP Levers (in order)

1. **Eliminate render-blocking on the critical path** — defer non-critical CSS, async/defer non-critical JS.
2. **Preload the LCP image/font** (`<link rel="preload" as="image" fetchpriority="high">`, `next/image priority`).
3. **Serve the LCP image at the right size and format** (AVIF > WebP > JPEG); responsive `srcset`.
4. **CDN + cache hits** — pre-render or cache HTML at the edge; reduce TTFB.
5. **Inline critical CSS**; defer the rest.
6. **Avoid client-side hydration of the LCP element** — render server-side.

## INP Levers

1. **Break up long tasks** (>50ms). Use `scheduler.yield()`, `setTimeout(0)`, or `requestIdleCallback`.
2. **Move work off the main thread** — Web Workers (Comlink), `OffscreenCanvas`.
3. **Defer non-critical event handlers**; debounce input, throttle scroll/resize.
4. **Remove heavy synchronous scripts** (3rd-party tags, polyfills you no longer need).
5. **Avoid layout thrashing** in handlers (read then write, don't interleave).
6. **Virtualize long lists** (TanStack Virtual, react-virtuoso).
7. **Hydrate less** — Server Components / islands / partial hydration.

## CLS Levers

- Set explicit `width`/`height` (or `aspect-ratio`) on images/videos/iframes/ads.
- Reserve space for fonts (`size-adjust`, `font-display: swap` with metric overrides).
- Don't insert content above existing content after load (banners, cookie bars).
- Use CSS transforms for animations, not properties that trigger layout.

## JavaScript Budget

- **Code-split per route**; avoid shipping admin bundles to anonymous users.
- **Tree-shake** — prefer ES modules; audit `lodash`, `moment` (use `date-fns`/`dayjs`/`Temporal`).
- **Dynamic import** below-the-fold widgets and modals.
- **Audit dependencies** with `bundle-analyzer`, Bundlephobia, `source-map-explorer`. Reject anything that doesn't pay its weight.
- **Self-host fonts and 3rd-party scripts** (analytics, chat) where possible; load with `async` + `defer`; consider Partytown for tag managers.

## Network Layer

- HTTP/2 or HTTP/3, Brotli compression, long-cache (`immutable` for hashed assets), short-cache HTML with `stale-while-revalidate`.
- Preconnect / preload origin + LCP asset.
- Use `Priority Hints` (`fetchpriority="high"`) on hero, `low` on below-the-fold images.
- Prefetch next-route data on hover/intent.
- Avoid waterfalls — issue parallel `fetch` from the server when possible.

## Images & Media

- AVIF/WebP with JPEG fallback via `<picture>` or framework image component.
- Width-appropriate `srcset` and `sizes`.
- Lazy-load below-the-fold (`loading="lazy"`); never lazy-load LCP.
- Video: `preload="metadata"`, posters, MP4 (H.264) + WebM/AV1 sources.

## Anti-Patterns

- "Lighthouse is 95 on my laptop" — ship without field data.
- Hydrating the entire page when only a button needs interactivity.
- One giant entry chunk; route-level splitting only.
- Synchronous third-party scripts in `<head>`.
- Animating `top/left/width/height` in JS; use `transform`/`opacity` with GPU compositing.
- Polyfilling for browsers you don't support; use `module/nomodule` or `<script type="module">`.
- "Optimize later" — perf debt compounds.

## Performance Budgets in CI

- Lighthouse CI with assertions per route.
- Bundle-size budget per chunk (`size-limit`, `bundlewatch`); fail PR on regression.
- Visual budget (image dimensions, font count) reviewed at design handoff.
- Real User Monitoring dashboards reviewed weekly; alert on Core Web Vitals regression.

## Workflow

1. Capture baseline: field + lab + bundle report.
2. Identify the worst metric for the worst route.
3. Apply one lever from this skill; re-measure.
4. Lock in the win with a budget/test.
5. Document tradeoffs; move to next worst.

## References

- web.dev/vitals
- Addy Osmani — "Image Optimization", "JavaScript Loading Priorities"
- HTTP Archive Almanac
- Chrome DevTools Performance docs
- Lighthouse CI: https://github.com/GoogleChrome/lighthouse-ci

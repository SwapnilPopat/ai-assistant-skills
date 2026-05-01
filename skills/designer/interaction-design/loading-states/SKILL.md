---
name: loading-states
description: Design loading, skeleton, streaming, and empty/error states using Nielsen's response thresholds and modern Suspense patterns (2026).
source: Nielsen Norman Group, web.dev, React Suspense, WCAG 2.2
---
# Loading States
Perceived performance is the product: pick the right loader for the wait, never ship a blank screen.

## When to Use
- Designing an async surface (list, detail page, search, dashboard).
- Choosing between skeleton, spinner, progress bar, or nothing.
- Specifying empty / loading / error / success state coverage.
- Implementing streaming SSR / React Suspense / RSC.
- Eliminating layout shift (CLS) from late-arriving content.

## Stack Baseline (2026)
| Concern | Tool / Standard |
|---|---|
| Streaming UI | React 19 Suspense + RSC, Next.js streaming, Remix `defer` |
| Skeletons | Tailwind `animate-pulse`, react-content-loader, design-system primitive |
| Determinate progress | `<progress>`, ARIA `role="progressbar"` with `aria-valuenow` |
| Indeterminate | Spinner w/ `aria-busy="true"` on container |
| Image placeholders | LQIP / blurhash, `<img loading="lazy" decoding="async">` |
| Layout stability | `aspect-ratio`, reserved skeleton height, Core Web Vitals CLS < 0.1 |
| Accessibility | `prefers-reduced-motion` for shimmer; SC 2.2.1 (Timing Adjustable) |

## Prerequisites
- Every async surface has all four states designed: idle, loading, empty, error, plus success.
- Skeleton primitives sized to match real content.
- Telemetry on TTFB, LCP, CLS, and slowest queries.

## Instructions
1. **Apply Nielsen's response thresholds.**
   | Wait | User perception | Pattern |
   |---|---|---|
   | < 100ms | Instantaneous | No indicator; just update |
   | 100ms–1s | Noticeable, still flow | Subtle: cursor wait, button spinner, skeleton |
   | 1–10s | Loss of focus | Progress bar (determinate if possible), skeleton matching layout, allow background |
   | > 10s | User leaves | Estimate, cancel, send-to-background, email when done |
2. **Pick the right indicator.**
   - **Skeleton** when the layout is known and content shape is stable (cards, lists, profile). Match real dimensions to prevent CLS.
   - **Spinner** when scope is unknown or area is small (button, inline action).
   - **Determinate progress** for measurable work (uploads, multi-step submission).
   - **Nothing** if response is < 200ms — flicker is worse than waiting.
3. **Avoid spinner flicker.** Delay showing a spinner by 200–300ms; once shown, keep it visible ≥ 500ms even if the response arrives sooner. Otherwise the loader strobes on fast connections.
4. **Author content-aware skeletons.** Match real element count, sizes, spacing. Animate with a slow horizontal gradient sweep, not a blink. Accessible markup:
   ```html
   <ul aria-busy="true" aria-live="polite">
     <li class="skeleton-row" aria-hidden="true"></li>
     <li class="skeleton-row" aria-hidden="true"></li>
   </ul>
   ```
   ```css
   .skeleton-row {
     height: 56px; border-radius: 8px;
     background: linear-gradient(90deg,#eee 25%,#f5f5f5 37%,#eee 63%);
     background-size: 400% 100%;
     animation: shimmer 1.4s ease-in-out infinite;
   }
   @keyframes shimmer { 0%{background-position:100% 0} 100%{background-position:-100% 0} }
   @media (prefers-reduced-motion: reduce) {
     .skeleton-row { animation: none; opacity: 0.7; }
   }
   ```
5. **Stream with Suspense for hierarchical loads.** Render shell instantly, suspend slow regions independently:
   ```tsx
   <Layout>
     <Header />
     <Suspense fallback={<FeedSkeleton />}>
       <Feed />
     </Suspense>
     <Suspense fallback={<SidebarSkeleton />}>
       <Sidebar />
     </Suspense>
   </Layout>
   ```
6. **Reserve space — kill CLS.** Use `aspect-ratio` for media, fixed `min-height` for skeletons, `width`/`height` attrs on `<img>`. Target CLS < 0.1. Never let late content shove existing content downward.
7. **Cover the four edge states alongside success.** Empty ("No results yet — try a broader filter"), loading (skeleton), error (inline retry), partial (some sections loaded, others retrying). Each is its own design, not an afterthought.
8. **Pair with optimistic UI** for mutations (see feedback-patterns); loading state appears only when optimism fails or the wait exceeds 1s.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Spinner shown for < 200ms responses | Strobe / flicker, feels broken | Delay 200ms before mount, min 500ms visible |
| Skeleton size doesn't match real content | Causes CLS jump on load | Reserve exact dimensions |
| Multiple stacked spinners | Visual noise, unclear progress | One coordinator per region |
| Blank white screen during route change | Users think app crashed | Render shell + skeletons immediately (streaming SSR) |
| Shimmer ignoring `prefers-reduced-motion` | Vestibular trigger; SC 2.3.3 | Static dim state in reduced-motion |
| No empty state designed | Generic "No data" or blank | Empathetic, actionable empty state |
| 30-second indeterminate spinner | User abandons | Switch to determinate or background w/ notify |

## Output Format
Deliver a **state coverage table** per surface: `idle | loading | empty | partial | error | success`, each with visual, ARIA wiring, copy, and trigger. Include a timing diagram (request start → skeleton at 0ms → content at Tms → CLS = 0).

## Authoritative References
- https://www.nngroup.com/articles/response-times-3-important-limits/
- https://web.dev/articles/cls
- https://react.dev/reference/react/Suspense
- https://web.dev/articles/optimize-lcp
- https://www.w3.org/WAI/ARIA/apg/patterns/alert/
- https://www.w3.org/WAI/WCAG22/Understanding/timing-adjustable.html
- https://www.refactoringui.com/

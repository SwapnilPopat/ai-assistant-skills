---
name: responsive-design
description: Design content-driven, mobile-first interfaces that adapt with container queries, fluid type/space via clamp(), intrinsic sizing, and proper handling of input modes, RTL, and reduced motion.
source: https://web.dev/learn/design/
---
# Responsive Design
Responsive isn't a phase — it's the default. Modern responsive design is content-driven, component-scoped (container queries), fluid (clamp/intrinsic), and input-aware.

## When to Use
- Designing a new product or feature that must work mobile through ultrawide.
- Replacing brittle media-query stacks with container queries and fluid sizing.
- Adding RTL, foldable, or large-screen support.
- Auditing a layout that breaks at in-between widths.
- Tuning typography, imagery, and interactions across input modes.

## Stack Baseline (2026)
| Concern | Choice |
|---|---|
| Strategy | Mobile-first, content-driven breakpoints ("break when content breaks") |
| Component adaptation | Container queries (`@container`); media queries reserved for page-level |
| Fluid sizing | `clamp(min, preferred, max)` for type, spacing, and tracks |
| Intrinsic | `min-content`, `max-content`, `fit-content`, `minmax()` |
| Images | `<picture>`, `srcset`/`sizes`, AVIF/WebP, `aspect-ratio`, `loading="lazy"` |
| Type | Variable fonts + fluid clamp; min 16 px body |
| Input | Pointer/hover media queries; 44 px minimum touch target |
| Internationalization | Logical properties; bidi `dir="auto"`; verify RTL mirrors |
| Motion | `prefers-reduced-motion: reduce` |
| Foldables | Viewport segments / `env(viewport-segment-*)` (progressive enhancement) |

## Prerequisites
- Layout grid and spacing/typography scales agreed.
- Understanding of which components are reused in multiple containers.
- Real content (not lorem) for testing edge widths.

## Instructions
1. **Mobile-first, content-out.** Design narrow, then expand. Add a breakpoint only when content demands it, not because a device exists.
2. **Use container queries for component adaptation.** A card, navbar, or filter shouldn't care about viewport width — only its parent's width.
3. **Make sizing fluid with `clamp()`** for typography, spacing, and image widths so layouts breathe between breakpoints instead of jumping.
4. **Prefer intrinsic sizing** (`auto-fit minmax`, `fit-content`) over hand-tuned widths so the browser solves layout you'd otherwise script.
5. **Adapt to input modes** with `pointer: coarse/fine` and `hover: hover/none` queries: 44 × 44 CSS px touch targets, hover states only for true hover devices.
6. **Ship responsive images** with `<picture>` + `srcset`/`sizes` and reserve space with `aspect-ratio` to prevent CLS.
7. **Internationalize**: logical properties (`margin-inline`, `inset-block`); verify RTL by toggling `dir="rtl"`; allow text expansion (~30% for de-DE).
8. **Honor user preferences**: `prefers-reduced-motion`, `prefers-reduced-data`, `prefers-color-scheme`.
9. **Test the in-between widths** (320, 360, 414, 600, 768, 900, 1024, 1280, 1440, 1920+) and on real devices, not just resize.

```css
:root {
  /* Fluid body type: 16 → 18 px between 360 → 1280 px viewport */
  --fs-body: clamp(1rem, 0.86rem + 0.6vw, 1.125rem);
  --space-section: clamp(2rem, 4vw + 1rem, 5rem);
}

/* Container-query card */
.card { container-type: inline-size; }
@container (min-width: 480px) {
  .card { display: grid; grid-template-columns: 1fr 2fr; gap: 1rem; }
}

/* Touch vs pointer */
@media (hover: hover) and (pointer: fine) {
  .btn:hover { background: var(--accent-hover); }
}
@media (pointer: coarse) {
  .btn { min-block-size: 44px; min-inline-size: 44px; }
}

@media (prefers-reduced-motion: reduce) {
  *, *::before, *::after { animation-duration: 0.001ms !important; transition: none !important; }
}
```

```html
<picture>
  <source type="image/avif" srcset="hero-480.avif 480w, hero-960.avif 960w, hero-1600.avif 1600w"
          sizes="(min-width: 1024px) 60vw, 100vw">
  <img src="hero-960.jpg" alt="" width="1600" height="900" loading="lazy" decoding="async"
       style="aspect-ratio: 16/9; inline-size: 100%; block-size: auto;">
</picture>
```

**Do**: design in fluid ranges, scope adaptation to components, reserve image space, test on devices.
**Don't**: use device-named breakpoints (`iphone-xl`), gate hover behavior on viewport width, ship fixed pixel type, forget RTL.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Device-driven breakpoints | New devices break the system | Content-driven, named by intent |
| Stepwise type at breakpoints | Jumpy reading experience | Fluid `clamp()` |
| Viewport-only adaptation | Reusable components fail in narrow slots | Container queries |
| No `aspect-ratio` on images | CLS, layout shift | Set `width`/`height` or `aspect-ratio` |
| Hover-only affordances | Touch users can't reach the action | Touch-equivalent (long-press, explicit button) |
| `left/right` everywhere | RTL breaks | Logical properties |
| Animations ignore reduced motion | Vestibular harm | `prefers-reduced-motion` guard |

## Output Format
Deliver: (1) breakpoint + container-query rationale (named by content state), (2) fluid type & spacing token table with `clamp()` formulas, (3) per-component adaptation matrix (compact / regular / expanded), (4) responsive image plan (formats, `sizes`, art direction), (5) input-mode and RTL test checklist, (6) device test plan.

## Authoritative References
- web.dev Learn Design — https://web.dev/learn/design/
- MDN Container Queries — https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_container_queries
- MDN Responsive Images — https://developer.mozilla.org/en-US/docs/Web/HTML/Responsive_images
- WCAG 2.2 Reflow & Target Size — https://www.w3.org/TR/WCAG22/
- CSS Values & Units L4 (`clamp()`) — https://www.w3.org/TR/css-values-4/
- Material 3 layout — https://m3.material.io/foundations/layout/applying-layout/window-size-classes
- Apple HIG — Adaptivity — https://developer.apple.com/design/human-interface-guidelines/layout

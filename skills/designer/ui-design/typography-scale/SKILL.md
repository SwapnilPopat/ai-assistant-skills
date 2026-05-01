---
name: typography-scale
description: Build a modular, fluid typography scale using variable fonts, clamp()-driven sizing, sensible line-height ratios, text-wrap balance/pretty, and a performant font-loading strategy.
source: https://www.w3.org/TR/css-fonts-4/
---
# Typography Scale
A typography scale is the rhythm section of a UI — a small set of sizes, weights, and line-heights that compose every text style and stay readable across devices, languages, and accessibility settings.

## When to Use
- Defining or replacing the type system in a design system.
- Migrating from static breakpoint sizes to fluid `clamp()` type.
- Adopting variable fonts and `font-variation-settings`.
- Tuning long-form reading or marketing typography (balance/pretty).
- Reviewing accessibility: minimum body size, line length, line height.

## Stack Baseline (2026)
| Concern | Choice |
|---|---|
| Ratio | Major Second 1.125, Minor Third 1.2, Major Third 1.25, Perfect Fourth 1.333 |
| Fonts | Variable fonts (Inter, Geist, Source Sans 3 VF, Roboto Flex); subset by Unicode-range |
| Loading | `font-display: swap`, `<link rel="preload" as="font" crossorigin>`, self-host or system stack |
| Fluid | `clamp(min, preferred, max)` per step |
| Line height | 1.1–1.2 display, 1.25–1.35 headings, 1.5–1.6 body, 1.65–1.75 long-form |
| Wrapping | `text-wrap: balance` (headings), `text-wrap: pretty` (body) |
| Trim | `text-box-trim: cap alphabetic` / `text-box-edge` (CSS Inline 3, where supported) |
| Fallbacks | `font-size-adjust: ex-height 0.5` to match metrics; `size-adjust` in `@font-face` |
| Accessibility | Body ≥ 16 px CSS; respect user font-size; line length 45–75 ch |

## Prerequisites
- Brand font(s) licensed and available as variable; fallback stack chosen.
- Spacing scale agreed (line-height + spacing should rhyme).
- Performance budget for font payload (e.g., ≤ 100 KB total fonts).

## Instructions
1. **Choose a ratio** appropriate to product tone (1.2 for dense product UI; 1.25–1.333 for marketing). Generate steps both up and down from a 16 px body anchor.
2. **Limit the scale to ~7–9 steps** with semantic names (`display`, `h1`, `h2`, `h3`, `subtitle`, `body`, `body-sm`, `caption`, `overline`). Components reference roles, not pixel sizes.
3. **Use variable fonts** and expose weight/optical-size/grade via `font-variation-settings`. One file, many cuts.
4. **Make sizes fluid with `clamp()`** so type breathes across viewports without breakpoint jumps.
5. **Set line-height by role**, not globally. Tight at the top of the scale, generous for body and long-form.
6. **Improve wrapping** with `text-wrap: balance` for headings (≤ 6 lines) and `text-wrap: pretty` for body to avoid orphans.
7. **Match fallback metrics** with `font-size-adjust` and `@font-face { size-adjust }` to eliminate layout shift on font swap.
8. **Respect accessibility**: never go below 16 px CSS for body; size in `rem` so user scaling works; keep line length 45–75 `ch`; ensure focus/selection contrast.
9. **Preload only the critical face(s)** (regular + bold) and lazy-load others. Subset to needed Unicode ranges.
10. **Test with real content** in target languages (long German words, CJK, Arabic) and with browser zoom 200%.

```css
@font-face {
  font-family: "Inter";
  src: url("/fonts/inter.woff2") format("woff2-variations");
  font-weight: 100 900;
  font-display: swap;
  size-adjust: 100%;
}

:root {
  /* Modular scale, ratio 1.25, fluid */
  --fs-caption: clamp(0.75rem, 0.71rem + 0.18vw, 0.8125rem);
  --fs-body-sm: clamp(0.875rem, 0.83rem + 0.2vw, 0.9375rem);
  --fs-body:    clamp(1rem,    0.94rem + 0.3vw, 1.125rem);
  --fs-h3:      clamp(1.25rem, 1.13rem + 0.6vw, 1.5rem);
  --fs-h2:      clamp(1.563rem,1.35rem + 1vw,   2rem);
  --fs-h1:      clamp(1.953rem,1.6rem + 1.7vw,  2.75rem);
  --fs-display: clamp(2.441rem,1.9rem + 2.7vw,  4rem);

  --lh-tight: 1.15; --lh-snug: 1.3; --lh-normal: 1.55; --lh-relaxed: 1.7;
  --measure: 65ch;
}

body {
  font: 400 var(--fs-body)/var(--lh-normal) "Inter", system-ui, sans-serif;
  font-size-adjust: ex-height 0.53;
  text-wrap: pretty;
}
h1, h2, h3 { font-variation-settings: "wght" 650, "opsz" 32; line-height: var(--lh-tight); text-wrap: balance; }
p, li     { max-inline-size: var(--measure); }
```

```html
<link rel="preload" href="/fonts/inter.woff2" as="font" type="font/woff2" crossorigin>
```

**Do**: anchor body at 16 px / 1 rem, use a single ratio, ship variable fonts, balance headings, pretty body.
**Don't**: hardcode `px` everywhere, use 6+ font families, set line-height with unitless values \< 1.2 for body, fight user zoom.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Body < 16 px | Forces zoom on mobile (iOS) | ≥ 16 px / 1 rem |
| Pixel sizes everywhere | Ignores user font scaling | Size in `rem`/`em` |
| One line-height for all | Body cramped or headings airy | Per-role line-heights |
| Loading 6 weights eagerly | LCP regressions | Subset + preload critical only |
| FOUT/CLS on font swap | Layout shift at LCP | Match metrics with `size-adjust`/`font-size-adjust` |
| Long measure (>90 ch) | Hard to track lines | `max-inline-size: 65ch` |
| Manual breakpoint sizes | Jumpy at edges | Fluid `clamp()` |
| `text-wrap: balance` on body | Slow on long paragraphs | Use `pretty` for body, `balance` only for headings |

## Output Format
Deliver: (1) scale table (role, size, line-height, weight, letter-spacing) with `clamp()` formulas, (2) Figma Text Styles matching tokens, (3) variable-font `@font-face` block + preload tags, (4) fallback metric overrides, (5) per-component usage map (which role goes where), (6) accessibility checklist (body size, measure, zoom, contrast).

## Authoritative References
- CSS Fonts Module Level 4 — https://www.w3.org/TR/css-fonts-4/
- CSS Inline Layout 3 (`text-box-trim`) — https://www.w3.org/TR/css-inline-3/
- MDN `text-wrap` — https://developer.mozilla.org/en-US/docs/Web/CSS/text-wrap
- web.dev Learn Typography — https://web.dev/learn/design/typography/
- WCAG 2.2 (text resize, spacing) — https://www.w3.org/TR/WCAG22/
- Material 3 Type — https://m3.material.io/styles/typography/overview
- Apple HIG — Typography — https://developer.apple.com/design/human-interface-guidelines/typography

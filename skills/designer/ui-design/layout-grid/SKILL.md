---
name: layout-grid
description: Define a modern layout system using CSS Grid, subgrid, container queries, and a 4/8 px base — with explicit columns, gutters, margins, breakpoint behavior, and safe-area handling.
source: https://www.w3.org/TR/css-grid-2/
---
# Layout Grid
A layout grid is the contract between design and engineering: a small set of columns, gutters, and tracks that lets every screen feel intentional and stays implementable in CSS Grid + container queries.

## When to Use
- Defining or replacing a grid for a design system / product family.
- Migrating from media-query layouts to component-driven container queries.
- Aligning Figma layout grids with shipped CSS (Tailwind v4, vanilla, or CSS-in-JS).
- Designing complex page templates (dashboards, marketing, editorial).
- Handling notch/safe-area, RTL, and large desktop displays.

## Stack Baseline (2026)
| Concern | Choice |
|---|---|
| Engine | CSS Grid Level 2 with `subgrid` (all evergreen browsers) |
| Adaptation | Container queries (`@container`) for components; media queries only for page chrome |
| Base unit | 4 px (typography & icon alignment) or 8 px (coarser product UIs) |
| Page columns | 4 / 8 / 12 (mobile / tablet / desktop) is conventional, content-driven OK |
| Sizing | `minmax()`, `auto-fit`, `auto-fill`, `clamp()` for fluid tracks |
| Safe areas | `env(safe-area-inset-*)`, `viewport-fit=cover` |
| RTL | Logical properties (`margin-inline`, `padding-block`); avoid `left/right` |
| Tooling | Figma layout grids + auto layout; Tailwind v4 `@theme` for tokens |

## Prerequisites
- Spacing scale (see spacing-system) and typography scale already defined.
- Breakpoint philosophy agreed (content-driven preferred).
- Decision on max content width for prose vs app shells.

## Instructions
1. **Pick a base unit** (4 px recommended) and align all gutters, margins, and track sizes to it.
2. **Define page-level columns and gutters** per breakpoint, e.g., 4 col / 16 px gutter / 16 px margin (mobile), 8 col / 24 px / 32 px (tablet), 12 col / 24 px / 48-96 px (desktop). Cap content width (e.g., `--page-max: 1280px`).
3. **Use CSS Grid as the implementation**, with named lines for clarity and `subgrid` so children align to the parent without duplicating tracks.
4. **Adopt container queries for components.** A card that lives in a sidebar and in a hero should adapt to its container, not the viewport.
5. **Use `auto-fit` + `minmax()`** for card grids so they reflow without media queries.
6. **Express asymmetry intentionally** with named areas (e.g., sidebar + main + aside dashboard).
7. **Handle safe areas and RTL** with `env()` and logical properties from day one.
8. **Document the grid as tokens** (`--grid-cols`, `--grid-gutter`, `--page-pad`) so Figma and code stay in sync.

```css
:root {
  --grid-cols: 4;
  --grid-gutter: 16px;
  --page-pad: max(16px, env(safe-area-inset-left));
  --page-max: 1280px;
}
@media (min-width: 768px)  { :root { --grid-cols: 8;  --grid-gutter: 24px; --page-pad: 32px; } }
@media (min-width: 1280px) { :root { --grid-cols: 12; --grid-gutter: 24px; --page-pad: clamp(48px, 6vw, 96px); } }

.page {
  display: grid;
  grid-template-columns:
    [full-start] var(--page-pad)
    [content-start] repeat(var(--grid-cols), 1fr) [content-end]
    var(--page-pad) [full-end];
  column-gap: var(--grid-gutter);
  max-inline-size: var(--page-max);
  margin-inline: auto;
}
.page > * { grid-column: content; }
.page > .full-bleed { grid-column: full; }

/* Subgrid: card aligns to page columns */
.card-row { display: grid; grid-template-columns: subgrid; grid-column: content; }

/* Container-query card grid */
.card-list { container-type: inline-size; display: grid; gap: var(--grid-gutter);
  grid-template-columns: repeat(auto-fit, minmax(min(280px, 100%), 1fr)); }
@container (min-width: 720px) { .card { grid-column: span 2; } }
```

**Do**: tokenize the grid, use subgrid for alignment, prefer container queries for components, ship logical properties.
**Don't**: hardcode pixel widths per component, reach for `float`/`absolute` for layout, use `left/right` over `inline-start/end`, design only at breakpoint extremes.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Media queries on components | Component breaks when reused at different widths | `container-type: inline-size` + `@container` |
| No max content width | Line lengths blow past 75ch on wide screens | `max-inline-size` + `clamp()` |
| Off-grid spacing | Visual rhythm collapses | Lock all values to base-unit token scale |
| Manual track duplication | Children drift from page columns | `grid-template-columns: subgrid` |
| Ignoring safe areas | Notch/cutout overlaps content | `env(safe-area-inset-*)` + `viewport-fit=cover` |
| `left/right` margins | Breaks RTL languages | Use logical properties |
| Designing only at 375/1440 | In-between widths look broken | Test 320, 600, 900, 1200, 1600+ |

## Output Format
Deliver: (1) grid token table per breakpoint (cols, gutter, margin, max width), (2) Figma layout-grid styles matching tokens, (3) reference CSS using Grid + subgrid + container queries, (4) page templates (marketing, app shell, dashboard, editorial), (5) documentation of named areas and `full-bleed` escape hatch.

## Authoritative References
- CSS Grid Layout Level 2 (subgrid) — https://www.w3.org/TR/css-grid-2/
- CSS Containment Level 3 (container queries) — https://www.w3.org/TR/css-contain-3/
- MDN CSS Grid — https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_grid_layout
- web.dev Learn CSS Layout — https://web.dev/learn/css/grid/
- Tailwind CSS v4 — https://tailwindcss.com/docs
- Material 3 layout — https://m3.material.io/foundations/layout/understanding-layout/overview
- Apple HIG layout — https://developer.apple.com/design/human-interface-guidelines/layout

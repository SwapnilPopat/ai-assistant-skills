---
name: icon-system
description: Specify and ship an SVG-first icon system with optical sizing, accessible markup, SVGO + svgr build pipeline, Figma library structure, and bundle-size budgets.
source: https://www.w3.org/TR/SVG2/
---
# Icon System
A disciplined SVG icon system that scales from 16 px UI affordances to brand-grade illustration without breaking accessibility, performance, or visual rhythm.

## When to Use
- Bootstrapping a new icon library or consolidating multiple legacy sets.
- Migrating from icon fonts or PNG sprites to SVG.
- Adding a new family (e.g., filled variant, duotone, brand) or optical size.
- Establishing an icon contribution workflow with Figma and code in lockstep.
- Enforcing a bundle-size budget (e.g., < 4 KB per route after tree-shaking).

## Stack Baseline (2026)
| Concern | Tool / Standard |
| --- | --- |
| Format | SVG 2, single-color (`currentColor`) for UI, multi-color tokenized for brand |
| Optical sizing | 16 / 20 / 24 grids minimum; 32 / 40 for touch & display |
| Source | Figma library with Components + Variants per family/size |
| Optimization | SVGO 3.x with custom config, `removeViewBox: false`, `prefixIds` on |
| Bundling | `@svgr/webpack` or `vite-plugin-svgr` for React; `svg-sprite` for sprite sheets |
| Delivery | Inline SVG component (preferred), `<use>` sprite, or HTTP-cached sprite per route |
| Accessibility | `aria-hidden="true"` for decorative; `role="img"` + `<title>` for meaningful |
| Touch target | ≥ 24×24 CSS px (WCAG 2.2 AA 2.5.8), 44×44 recommended |
| Budget | Per-route SVG payload tracked in CI (e.g., size-limit, bundlewatch) |

## Prerequisites
- Defined keyline grid and stroke spec per optical size.
- Family decision: outline / filled / duotone / brand (and combinations).
- Naming convention agreed (see *Instructions* §3).
- Figma library with publishing rights and a token for icon color.

## Instructions
1. **Define the grid system.** For each optical size, document live area, keylines (square, circle, vertical, horizontal), and stroke width:
   - 16: 14 px live area, 1.25 px stroke
   - 20: 18 px live area, 1.5 px stroke
   - 24: 20 px live area, 1.5 px stroke
   - 32: 28 px live area, 2 px stroke
2. **Author once per optical size.** Do *not* scale 24 → 16; redraw to keep stroke weight and detail balanced.
3. **Naming convention.**
   - File: `icon-{family}-{name}-{size}.svg` (e.g., `icon-outline-arrow-right-24.svg`).
   - React component: `IconArrowRight` (size as prop).
   - Categories: `action`, `nav`, `content`, `comms`, `media`, `status`, `file`, `device`, `brand`.
4. **Single-color contract.** All UI icons use `fill="currentColor"` or `stroke="currentColor"` — never hard-coded hex. Multi-color icons reference tokens via CSS variables exposed on the host.
5. **Accessibility markup.**
   ```html
   <!-- Decorative: paired with adjacent text -->
   <button>
     <svg aria-hidden="true" focusable="false" width="20" height="20" viewBox="0 0 20 20">…</svg>
     Save
   </button>

   <!-- Meaningful: icon-only control -->
   <button aria-label="Close dialog">
     <svg role="img" aria-hidden="true" focusable="false" width="20" height="20" viewBox="0 0 20 20">…</svg>
   </button>

   <!-- Inline informational icon -->
   <svg role="img" aria-labelledby="warn-title" width="16" height="16" viewBox="0 0 16 16">
     <title id="warn-title">Warning</title>
     …
   </svg>
   ```
6. **Build pipeline.** SVGO normalizes (`removeViewBox: false`, `cleanupIds`, `convertColors` to `currentColor`). svgr generates typed React components with `size`, `title`, `titleId` props. Tree-shake at import: `import IconArrowRight from '@org/icons/ArrowRight'`.
7. **Sprite delivery option.** For static marketing surfaces, generate a single sprite (`icons.svg`) and reference via `<use href="/icons.svg#arrow-right-24" />` with HTTP caching.
8. **Bundle budget.** Add `size-limit` rule per route; fail PR if exceeded. Reject icons that duplicate existing semantics.
9. **Figma structure.** One library file. Pages by family; components per icon with size variants. Publish on every release; consumers update via Figma's library updates.
10. **Contribution workflow.** Proposal issue → Figma component on grid → SVG export → SVGO/lint check → review for redundancy → merge → release minor version.
11. **Deprecation.** Mark icon `@deprecated` in JSDoc with replacement; remove after ≥ 2 minor versions.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Icon fonts | Poor a11y, no multi-color, FOIT, blurry sub-pixel | SVG only |
| Scaling 24 → 16 | Strokes get fuzzy, detail clogs | Redraw per optical size |
| Hard-coded hex fills | Breaks under theming and dark mode | `currentColor` + token refs |
| Missing `focusable="false"` on inline `<svg>` in IE/legacy edge | Tab traps focus on the SVG | Always set `focusable="false"` for decorative icons |
| Decorative icon labeled, meaningful icon unlabeled | Screen readers announce noise or nothing | Apply correct pattern from §5 |
| Unbounded library growth | Bundle bloat, duplicate semantics | Mandatory dedupe review + size-limit |
| Stripping `viewBox` in SVGO | Icons no longer scale | Disable `removeViewBox` |

## Output Format
Deliver: an icon spec doc (grid, sizes, families, naming, a11y rules), a Figma library link, a versioned `@org/icons` package with per-icon React components + a sprite, an SVGO config, contribution guide, and a CI check enforcing the bundle-size budget.

## Authoritative References
- SVG 2 — https://www.w3.org/TR/SVG2/
- SVGO — https://github.com/svg/svgo
- SVGR — https://react-svgr.com/
- WCAG 2.2 Target Size — https://www.w3.org/TR/WCAG22/#target-size-minimum
- Material Symbols (optical size reference) — https://fonts.google.com/icons
- Apple SF Symbols — https://developer.apple.com/sf-symbols/
- Figma libraries — https://help.figma.com/hc/en-us/articles/360041051154

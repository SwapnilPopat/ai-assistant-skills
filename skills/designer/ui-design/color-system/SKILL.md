---
name: color-system
description: Engineer a perceptually uniform, accessible, multi-mode color system using OKLCH tokens, semantic mapping, WCAG/APCA contrast targets, and color-blind-safe data ramps.
source: https://www.w3.org/TR/css-color-4/
---
# Color System
A production color system encodes brand, neutral, semantic, and data-viz hues as perceptually uniform tokens that are mode-aware, contrast-verified, and machine-checkable.

## When to Use
- Bootstrapping a design system or replacing legacy hex palettes.
- Adding a dark mode, high-contrast mode, or `forced-colors` support.
- Auditing accessibility (WCAG 2.2 AA / AAA, APCA Lc) across components.
- Defining a colorblind-safe categorical or sequential ramp for data viz.
- Aligning Figma Variables/Modes with CSS custom properties at build time.

## Stack Baseline (2026)
| Layer | Choice |
|---|---|
| Color space | OKLCH (CSS Color 4) for ramps; sRGB only for legacy export |
| Authoring | Figma Variables + Modes (light/dark/HC), Tokens Studio, Style Dictionary |
| CSS | `oklch()`, `color-mix(in oklch, ...)`, `color-scheme`, `light-dark()` |
| Contrast | WCAG 2.2 AA (4.5:1 text, 3:1 UI) baseline; APCA Lc 60/75 for fluent UIs |
| CVD testing | Sim Daltonism, Stark, Figma plugins; verify Deuter-/Prot-/Tritanopia |
| Forced colors | `forced-colors: active`, `system-color()` keywords |

## Prerequisites
- Brand hue(s) defined; reference logo color in OKLCH.
- Token pipeline (Style Dictionary, Tokens Studio, or equivalent).
- Contrast linter in CI (e.g., `@adobe/leonardo-contrast-colors`, `apca-w3`).

## Instructions
1. **Layer the system**: `primitive` (raw ramps) → `alias/semantic` (role) → `component` (slot). Never let components reference primitives directly.
2. **Build perceptual ramps in OKLCH**, fixing chroma and stepping lightness on a smooth curve (e.g., L: 0.98, 0.95, 0.90, 0.82, 0.72, 0.62, 0.52, 0.42, 0.32, 0.22, 0.14). Same lightness across hues yields equal perceived contrast — unlike HSL.
3. **Define semantic tokens** (`--color-bg`, `--color-fg`, `--color-border`, `--color-accent`, `--color-success/warning/danger/info`) plus state variants (`-hover`, `-pressed`, `-subtle`, `-on`).
4. **Author multi-mode tokens** with `light-dark()` or `@media (prefers-color-scheme)`; declare `color-scheme: light dark` on `:root` so form controls and scrollbars adapt.
5. **Verify contrast**: WCAG AA for compliance gates, APCA Lc ≥ 60 for body, ≥ 75 for fine/non-bold text. Block PRs that regress.
6. **Design data ramps separately** from brand: categorical (max 8, CVD-safe like Okabe-Ito), sequential (Viridis/Magma), diverging (BrBG/RdBu). Never recycle brand hues for series identity.
7. **Handle forced colors** by mapping critical UI to `CanvasText`, `Canvas`, `LinkText`, `ButtonFace` and removing decorative backgrounds inside `@media (forced-colors: active)`.

```css
:root {
  color-scheme: light dark;

  /* Primitive ramp (brand, hue ~250) */
  --brand-50:  oklch(0.98 0.02 255);
  --brand-500: oklch(0.62 0.18 255);
  --brand-700: oklch(0.45 0.16 255);
  --brand-900: oklch(0.25 0.10 255);

  /* Semantic tokens via light-dark() */
  --color-bg:        light-dark(oklch(0.99 0 0), oklch(0.16 0.01 255));
  --color-surface:   light-dark(oklch(0.97 0 0), oklch(0.20 0.01 255));
  --color-fg:        light-dark(oklch(0.20 0.02 255), oklch(0.96 0.01 255));
  --color-fg-muted:  light-dark(oklch(0.45 0.02 255), oklch(0.72 0.01 255));
  --color-accent:    light-dark(var(--brand-500), oklch(0.72 0.16 255));
  --color-accent-on: light-dark(white, oklch(0.14 0.02 255));

  /* Hover via color-mix — no extra token needed */
  --color-accent-hover: color-mix(in oklch, var(--color-accent) 88%, black);
}

@media (forced-colors: active) {
  :root { --color-accent: LinkText; --color-fg: CanvasText; --color-bg: Canvas; }
}
```

**Do**: lock chroma per hue family, ship CVD-tested data ramps, gate PRs on contrast.
**Don't**: hand-pick hex, reuse brand hues for series, encode meaning in color alone, ship pure `#000` on `#fff` (use ~`oklch(0.18 0 0)` on `oklch(0.98 0 0)`).

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| HSL ramps with constant lightness | HSL lightness is non-perceptual — yellow looks blinding next to navy | Use OKLCH; equalize `L` across hues |
| Tinting via `rgba(0,0,0,.X)` over color | Muddy, mode-fragile, and unreadable on photos | `color-mix(in oklch, var(--c) X%, white)` |
| Single contrast check for all text | Misses fine/non-bold failures and large-text passes | Combine WCAG AA gate with APCA Lc thresholds |
| Brand hues used as data series | Confuses identity vs. encoding; usually CVD-unsafe | Adopt Okabe-Ito or ColorBrewer for series |
| No `forced-colors` styles | Windows High Contrast renders broken UIs | Map essentials to system colors; remove decoration |
| Dark mode = inverted light | Saturated brand burns; surfaces flatten | Re-tune chroma/lightness per mode |

## Output Format
Deliver: (1) token JSON (W3C Design Tokens format) with primitive + semantic layers, (2) CSS custom-property sheet using `oklch()` + `light-dark()`, (3) Figma Variables file with Light/Dark/HC modes, (4) contrast report (WCAG + APCA) per text/surface pair, (5) usage guide with do/don't swatches.

## Authoritative References
- CSS Color Module Level 4 — https://www.w3.org/TR/css-color-4/
- WCAG 2.2 — https://www.w3.org/TR/WCAG22/
- APCA Contrast (draft, WCAG 3) — https://git.apcacontrast.com/
- MDN `oklch()` and `color-mix()` — https://developer.mozilla.org/en-US/docs/Web/CSS/color_value/oklch
- Material 3 color system — https://m3.material.io/styles/color/system/overview
- Refactoring UI — https://www.refactoringui.com/
- Okabe-Ito CVD-safe palette — https://jfly.uni-koeln.de/color/

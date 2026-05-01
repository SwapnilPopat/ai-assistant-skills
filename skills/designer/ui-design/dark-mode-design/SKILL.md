---
name: dark-mode-design
description: Design dark themes that are mode-aware (not inverted), use translucent elevation, desaturated brand hues, OS-respecting tokens, and verified contrast in low-luminance contexts.
source: https://m3.material.io/styles/color/dark-theme
---
# Dark Mode Design
Dark mode is a parallel theme — not an inversion. Done well, it reduces glare in low light, preserves brand identity, and respects user, OS, and accessibility signals.

## When to Use
- Adding a dark theme to an existing product or design system.
- Reviewing a dark theme that feels muddy, glaring, or low-contrast.
- Supporting OS-level theme switching (`prefers-color-scheme`).
- Tuning brand and data colors for low-luminance backgrounds.
- Validating illustration, imagery, and code-syntax assets in dark.

## Stack Baseline (2026)
| Concern | Choice |
|---|---|
| Detection | `prefers-color-scheme: dark`, user override stored in `localStorage` + `data-theme` |
| Tokens | Same semantic names, different mode values; `light-dark()` or mode-scoped `@media` |
| Browser hint | `color-scheme: light dark` on `:root` for native form controls |
| Elevation | Translucent overlays (Material 3) — lighter surface as elevation rises |
| Reduced motion | `prefers-reduced-motion` to disable theme cross-fade |
| Contrast | WCAG AA 4.5:1 body / 3:1 UI; APCA Lc 60+ for fluent UIs in dark mode |
| Imagery | Dark-variant SVG/illustrations, `<picture>` + `prefers-color-scheme` |

## Prerequisites
- A semantic token layer in place (see color-system skill).
- Brand hues expressed in OKLCH so chroma can be retuned safely.
- Component library with theming hooks (CSS vars or theme provider).

## Instructions
1. **Don't invert — re-tune.** Build dark values from semantic tokens, not by flipping primitives. Use `light-dark()` or attribute-scoped variables.
2. **Avoid pure black and pure white.** Background ~`oklch(0.16 0.01 255)`, body text ~`oklch(0.94 0.01 255)`. Pure black causes halation against white text; pure white burns at night.
3. **Express elevation with translucency**, not drop shadows. Each surface tier is a white overlay at increasing alpha (e.g., 0%, 5%, 8%, 11%, 14%) over the base background.
4. **Desaturate brand and semantic colors** for dark backgrounds — typically reduce chroma 15-30% and raise lightness so they don't vibrate. Recompute, don't dim.
5. **Respect OS + user preference**: default to `prefers-color-scheme`, store explicit choice, expose three states (light / dark / system).
6. **Re-check contrast in dark mode** specifically; WCAG ratios are symmetric but perceptual contrast is not. Verify with APCA on real backgrounds.
7. **Treat assets**: ship dark-variant illustrations, dim photographic imagery (~`filter: brightness(.85) contrast(1.05)`), provide light-on-dark logo lockup, retune syntax highlighting.
8. **Cross-fade gracefully** but disable under `prefers-reduced-motion: reduce`.

```css
:root {
  color-scheme: light dark;
  --bg:        light-dark(oklch(0.99 0 0), oklch(0.16 0.01 255));
  --surface-1: light-dark(oklch(0.97 0 0), color-mix(in oklch, var(--bg), white 5%));
  --surface-2: light-dark(oklch(0.95 0 0), color-mix(in oklch, var(--bg), white 8%));
  --surface-3: light-dark(oklch(0.93 0 0), color-mix(in oklch, var(--bg), white 12%));
  --fg:        light-dark(oklch(0.20 0.02 255), oklch(0.94 0.01 255));
  --accent:    light-dark(oklch(0.55 0.17 255), oklch(0.78 0.13 255));
}

[data-theme="dark"] { color-scheme: dark; }
[data-theme="light"] { color-scheme: light; }

@media (prefers-reduced-motion: no-preference) {
  :root { transition: background-color .2s ease, color .2s ease; }
}
```

```html
<picture>
  <source srcset="hero-dark.avif" media="(prefers-color-scheme: dark)" />
  <img src="hero-light.avif" alt="" />
</picture>
```

**Do**: re-tune brand chroma, layer translucent surfaces, audit every component in dark.
**Don't**: ship `#000`/`#fff` text pairs, reuse light shadows verbatim, rely on hue alone for state.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Pure black background | Halation/smearing on OLED with white text | Use ~`oklch(0.16 0.01 H)` |
| Inverted brand colors | Saturated hues vibrate and lose identity | Lower chroma, raise L; recompute in OKLCH |
| Drop-shadow elevation | Invisible on dark surfaces | Translucent white overlay per tier |
| One contrast pass for both modes | Dark passes WCAG but feels low-contrast | Add APCA Lc check per mode |
| No system preference respect | Users on auto-dark see flash of light | `prefers-color-scheme` + `color-scheme` |
| Photos look harsh | Bright media glares against dark UI | Slight `brightness/contrast` filter or art-direct |

## Output Format
Deliver: (1) dark-mode token map mirroring semantic light tokens, (2) elevation overlay scale, (3) per-component visual diff (light vs dark) for primary surfaces, controls, and states, (4) contrast report for dark mode, (5) asset list (illustration/photo/logo variants), (6) theme-toggle UX spec (light / dark / system).

## Authoritative References
- Material 3 Dark Theme — https://m3.material.io/styles/color/dark-theme
- Apple HIG — Dark Mode — https://developer.apple.com/design/human-interface-guidelines/dark-mode
- MDN `prefers-color-scheme` — https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-color-scheme
- MDN `color-scheme` — https://developer.mozilla.org/en-US/docs/Web/CSS/color-scheme
- CSS Color 4 (`light-dark()`, `color-mix()`) — https://www.w3.org/TR/css-color-4/
- WCAG 2.2 — https://www.w3.org/TR/WCAG22/
- APCA — https://git.apcacontrast.com/

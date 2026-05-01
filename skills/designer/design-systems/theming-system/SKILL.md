---
name: theming-system
description: Architect a multi-brand, multi-mode theming system using OKLCH ramps, CSS custom properties, `color-scheme`, `forced-colors`, and Figma Variable modes — with a no-flash theme switcher.
source: https://www.w3.org/TR/css-color-4/
---
# Theming System
A theming architecture where one component library serves many brands and modes (light, dark, high-contrast, density) by overriding semantic tokens only — never by forking components.

## When to Use
- Shipping dark mode, high-contrast mode, or a density variant.
- Building a white-label / multi-brand product where partners override colors and type.
- Migrating from Sass `@if $theme` branching to runtime CSS custom properties.
- Implementing a theme switcher without FOUC / theme flash on first paint.
- Supporting Windows High Contrast / `forced-colors: active` cleanly.

## Stack Baseline (2026)
| Concern | Standard |
| --- | --- |
| Token model | W3C DTCG, 3-tier (primitive → semantic → component); themes override semantic only |
| Color space | OKLCH for perceptually uniform ramps; sRGB / Display-P3 outputs via CSS Color 4 |
| Runtime | CSS custom properties on `:root[data-theme]` / `:root[data-brand]` / `:root[data-density]` |
| OS hints | `prefers-color-scheme`, `prefers-contrast`, `prefers-reduced-motion`, `forced-colors` |
| Browser hint | `color-scheme: light dark` to fix native form controls and scrollbars |
| Design source | Figma Variable Collections with modes per theme/mode, synced via Tokens Studio |
| No-flash | Inline pre-hydration script reads stored preference and sets `data-theme` before first paint |
| Build vs runtime | Build-time per brand bundle for white-label SaaS; runtime switching for in-app theme toggles |

## Prerequisites
- DTCG token system in place with semantic tier defined.
- Components consume *only* semantic tokens (lint-enforced).
- Brand inputs (palette seeds, type, radius preference) gathered.

## Instructions
1. **Lock the override layer.** Themes override semantic tokens only. Primitives stay constant; component tokens reference semantic. This guarantees a new theme never requires component edits.
2. **Generate ramps in OKLCH.** From a brand seed, generate 50–950 steps with constant chroma and predictable lightness deltas, then snap to AA contrast targets:
   ```css
   :root {
     --color-brand-500: oklch(62% 0.18 255);
     --color-brand-600: oklch(55% 0.18 255);
     --color-brand-700: oklch(48% 0.18 255);
   }
   ```
3. **Declare semantic mappings per mode.** Each mode is a CSS scope:
   ```css
   :root, [data-theme="light"] {
     color-scheme: light;
     --color-surface-default: oklch(99% 0 0);
     --color-text-on-surface: oklch(15% 0.01 255);
     --color-action-primary: var(--color-brand-600);
     --color-action-primary-fg: oklch(99% 0 0);
   }
   [data-theme="dark"] {
     color-scheme: dark;
     --color-surface-default: oklch(16% 0.01 255);
     --color-text-on-surface: oklch(96% 0.01 255);
     --color-action-primary: var(--color-brand-400);
     --color-action-primary-fg: oklch(12% 0.01 255);
   }
   [data-theme="hc-dark"] {
     color-scheme: dark;
     --color-surface-default: oklch(8%  0 0);
     --color-text-on-surface: oklch(100% 0 0);
     --color-action-primary: oklch(85% 0.18 255);
     --color-action-primary-fg: oklch(8%  0 0);
   }
   ```
4. **Honor OS preferences as default**, but let user override:
   ```css
   @media (prefers-color-scheme: dark) {
     :root:not([data-theme]) { color-scheme: dark; /* dark vars… */ }
   }
   @media (prefers-contrast: more) { /* HC overrides */ }
   @media (forced-colors: active) {
     :root { forced-color-adjust: none; }
     .button { background: ButtonFace; color: ButtonText; border: 1px solid ButtonText; }
   }
   ```
5. **No-flash switcher.** Inline a tiny script in `<head>` (before stylesheets) to set `data-theme` from `localStorage` or OS preference:
   ```html
   <script>
     (function () {
       try {
         var t = localStorage.getItem('theme');
         if (!t) t = matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
         document.documentElement.setAttribute('data-theme', t);
       } catch (e) {}
     })();
   </script>
   ```
6. **Multi-brand / white-label.** Use `data-brand="acme"` as an additional scope; ship one bundle for SaaS multi-tenant or per-brand bundles for hard isolation. Brand overrides change semantic action / surface tokens; never component structure.
7. **Density.** Treat as a dimension axis with its own token group (`space.inset.*`, control heights). Apply via `data-density="compact|comfortable|spacious"`.
8. **Figma parity.** Each runtime mode = one Figma Variable mode in the same Collection. Tokens Studio syncs both directions.
9. **CI contrast guardrails.** For every theme × mode, compute WCAG ratios for every text-on-surface and UI-element pair; fail PR on AA regression.
10. **Themeable vs fixed contract.** Document which tokens are themeable (semantic) and which are not (brand marks, illustration palettes that must remain constant).

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Inverting light → dark | Hurts hierarchy and readability | Re-derive ramps; use elevation-by-lightness, not shadows |
| Forgetting `color-scheme` | Native controls and scrollbars stay light in dark mode | Set `color-scheme` per theme |
| Theme flash on load | Visible white flash in dark UA | Inline pre-hydration script in `<head>` |
| Branding via component variants | Fork explosion, untested combinations | Brand via semantic token override |
| Ignoring `forced-colors` | Windows HC users see invisible icons/borders | Add `@media (forced-colors: active)` styles + `forced-color-adjust: none` selectively |
| Hex in semantic tokens | Can't re-derive for brand override | Author semantic in OKLCH or via primitive refs |
| Unmeasured contrast across modes | AA regressions slip through | CI ratio check per theme |

## Output Format
Deliver: a theming architecture doc with the override-layer rule, per-mode CSS files (or generated outputs), a `data-theme` / `data-brand` / `data-density` contract, the no-flash switcher snippet, Figma Variable Collection mapping, contrast-CI script, and a themeable-vs-fixed token table.

## Authoritative References
- W3C CSS Color 4 — https://www.w3.org/TR/css-color-4/
- W3C Design Tokens Format — https://design-tokens.github.io/community-group/format/
- MDN `prefers-color-scheme` — https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-color-scheme
- MDN `forced-colors` — https://developer.mozilla.org/en-US/docs/Web/CSS/@media/forced-colors
- MDN `color-scheme` — https://developer.mozilla.org/en-US/docs/Web/CSS/color-scheme
- OKLCH color picker — https://oklch.com/
- Figma Variables — https://help.figma.com/hc/en-us/articles/15339657135383

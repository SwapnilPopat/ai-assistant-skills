---
name: illustration-style
description: Define a scalable illustration system with explicit visual language, token-driven color, dark-mode variants, accessible markup, and an SVG/Lottie export pipeline tuned for performance.
source: https://developer.mozilla.org/en-US/docs/Web/SVG
---
# Illustration Style
A durable illustration system codifies geometry, palette, and behavior so any contributor can produce on-brand artwork that ships fast, themes correctly, and stays accessible.

## When to Use
- Establishing or rebooting an illustration system across a product family.
- Onboarding external illustrators or agencies who need a contract.
- Adding dark-mode parity, motion, or accessibility to existing artwork.
- Setting up an SVG/Lottie export and optimization pipeline.
- Auditing an inconsistent library of empty states, hero art, or spot icons.

## Stack Baseline (2026)
| Concern | Choice |
|---|---|
| Authoring | Figma (vector), Illustrator, Rive (interactive), Procreate (raster source) |
| Format | SVG for static; Lottie (dotLottie) for animation; AVIF/WebP for raster |
| Optimization | SVGO with safe config; `lottie-optimize`; raster sized via `<picture>` |
| Theming | `currentColor` + CSS custom properties referencing design tokens |
| Dark mode | Paired SVG variants or token-driven fills swapped via `prefers-color-scheme` |
| Motion | Lottie/Rive; respect `prefers-reduced-motion: reduce` |
| Accessibility | `role="img"` + `<title>`/`<desc>` or `aria-label`; decorative → `aria-hidden` |
| Delivery | Inline SVG for theming, sprite/symbol for repeats, CDN for hero art |

## Prerequisites
- Brand palette and design tokens already defined.
- Grid and spacing scale agreed (illustration anchors to it).
- Repository for shared source files (Figma library, Git LFS, or DAM).

## Instructions
1. **Codify the visual language**: geometry (geometric vs organic), perspective (flat, 2.5D iso, 3D), line system (stroke weight in px tied to scale tier, corner radius, endpoints), fill style (solid, gradient ramp limits), and texture rules.
2. **Constrain the palette** to a documented subset of design tokens (e.g., 1 brand hue + 2 supporting + 3 neutrals). Forbid out-of-system colors. Specify gradient stops in OKLCH for perceptual smoothness.
3. **Define the library taxonomy**: spot (16-48 px), inline (48-160 px), scene/empty-state (240-480 px), hero (≥480 px). Each tier locks min/max stroke and detail level.
4. **Author for theming** — use `currentColor` for monochrome marks; reference `var(--illustration-accent)` etc. for multi-color so dark mode swaps automatically.
5. **Ship dark-mode variants** when single-token swap is insufficient (e.g., line art with light strokes on dark). Use `<picture>` with `prefers-color-scheme` source.
6. **Make it accessible**: meaningful illustrations get `<title>` + `<desc>`; decorative get `aria-hidden="true"` and `role="presentation"`. Never encode required information in illustration alone.
7. **Animate sparingly**: Lottie/Rive for narrative, CSS for micro-motion. Always pair with a static fallback under `prefers-reduced-motion: reduce`.
8. **Optimize before ship**: SVGO with `removeViewBox: false`, `cleanupIds`, `mergePaths`; flatten transforms; subset gradients. Performance budget: spot ≤ 4 KB, scene ≤ 30 KB, Lottie ≤ 80 KB JSON / 20 KB dotLottie.
9. **Document and govern**: contribution guide, review checklist, file naming (`category-name-variant.svg`), and a Figma component library mirroring shipped assets.

```svg
<svg viewBox="0 0 240 160" role="img" aria-labelledby="empty-title empty-desc"
     xmlns="http://www.w3.org/2000/svg" fill="none" stroke="currentColor" stroke-width="2">
  <title id="empty-title">No projects yet</title>
  <desc id="empty-desc">An empty folder with a plus sign, suggesting the user create their first project.</desc>
  <rect x="40" y="50" width="160" height="90" rx="8" stroke="var(--illustration-line, currentColor)"/>
  <circle cx="180" cy="50" r="14" fill="var(--illustration-accent, #0072B2)" stroke="none"/>
</svg>
```

```html
<picture>
  <source srcset="/illus/onboarding-dark.svg" media="(prefers-color-scheme: dark)">
  <img src="/illus/onboarding-light.svg" alt="Welcome aboard" width="480" height="320">
</picture>
```

**Do**: lock palette, anchor to spacing/grid, theme via tokens, optimize, document.
**Don't**: ship raw exports with embedded fonts or inline IDs, use color outside the system, animate without a reduced-motion fallback, or rely on artwork to convey required info.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Hardcoded fills | Breaks dark mode and theming | Use `currentColor` and `var(--illustration-*)` |
| One-off colors | Erodes brand cohesion | Constrain to palette subset; lint exports |
| Mixed perspectives | Inconsistent visual language | Pick flat OR iso OR 3D and document |
| Unoptimized SVG | 200 KB "icons," CLS, slow LCP | SVGO + budget per tier |
| Missing alt semantics | Screen-reader users miss meaning | `<title>`/`<desc>` or `aria-hidden` |
| Animation without fallback | Triggers vestibular issues | `prefers-reduced-motion` static frame |
| Inline IDs from Figma | DOM ID collisions across instances | `cleanupIds` in SVGO; use `<symbol>` |

## Output Format
Deliver: (1) style guide PDF/Storybook with do/don't examples, (2) Figma library with components per tier, (3) tokenized SVG/Lottie assets in repo, (4) export pipeline (SVGO config, naming, perf budget), (5) accessibility + dark-mode variant matrix, (6) contributor checklist.

## Authoritative References
- MDN SVG — https://developer.mozilla.org/en-US/docs/Web/SVG
- SVGO — https://github.com/svg/svgo
- LottieFiles dotLottie — https://dotlottie.io/
- Rive — https://rive.app/community/doc/
- W3C WAI Images Tutorial — https://www.w3.org/WAI/tutorials/images/
- Material 3 — Imagery & illustration — https://m3.material.io/styles/imagery/overview
- Apple HIG — Images — https://developer.apple.com/design/human-interface-guidelines/images

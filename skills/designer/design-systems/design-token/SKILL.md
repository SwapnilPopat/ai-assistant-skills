---
name: design-token
description: Architect a 3-tier design token system in W3C DTCG JSON, sync Figma Variables ↔ Tokens Studio, and ship multi-platform outputs via Style Dictionary 4.
source: https://design-tokens.github.io/community-group/format/
---
# Design Token
A prescriptive blueprint for tokens that survive theming, multi-brand, dark/HC modes, and cross-platform output without hand-edited duplicates.

## When to Use
- Bootstrapping a new design system or migrating from Sass variables / CSS hex values.
- Adding a new theme, brand, mode (dark, high contrast, dimmed), or density.
- Replacing ad-hoc Figma styles with Figma Variables and binding them to code.
- Standardizing handoff between design (Tokens Studio) and engineering (Style Dictionary).
- Enforcing token-only consumption in components via lint rules.

## Stack Baseline (2026)
| Layer | Tool / Standard |
| --- | --- |
| Format | W3C Design Tokens Community Group (DTCG) draft — `$value`, `$type`, `$description` |
| Source of truth | Tokens Studio for Figma + Figma Variables (bidirectional sync via Tokens Studio sync engine) |
| Build | Style Dictionary 4 (with custom transforms / formats) |
| Outputs | CSS custom properties, Tailwind preset, iOS Swift, Android XML/Compose, JSON for native apps |
| Color model | OKLCH for perceptual scales, sRGB / Display P3 fallbacks, contrast-aware ramps |
| Modes | light / dark / high-contrast / forced-colors / density-compact / density-comfortable |
| Governance | GitHub PR review, Chromatic visual diff per token change, semantic versioning of token package |

## Prerequisites
- Brand color, type, and spacing decisions ratified (or explicitly placeholder).
- Decision on tier naming: primitive / semantic / component.
- A repository for tokens (`@org/tokens`) consumable by web, iOS, Android.
- Tokens Studio installed and Figma file using Variables (not legacy Styles only).

## Instructions
1. **Establish the 3-tier model.**
   - **Tier 1 — Primitive (a.k.a. global / reference):** raw values, never used directly by components. Examples: `color.blue.500`, `space.4`, `font.size.300`.
   - **Tier 2 — Semantic / alias:** intent-based references that themes override. Examples: `color.surface.default`, `color.text.on-surface`, `color.action.primary.default`.
   - **Tier 3 — Component:** scoped to a component, references tier 2 only. Examples: `button.primary.bg.hover`.
2. **Author in DTCG JSON.** Co-locate primitives, then alias files per theme/mode:
   ```json
   {
     "color": {
       "blue": {
         "500": { "$value": "oklch(62% 0.18 255)", "$type": "color", "$description": "Brand primary 500" }
       },
       "action": {
         "primary": {
           "default": { "$value": "{color.blue.500}", "$type": "color" },
           "hover":   { "$value": "{color.blue.600}", "$type": "color" },
           "fg":      { "$value": "{color.neutral.0}", "$type": "color" }
         }
       }
     },
     "space": {
       "4": { "$value": "4px", "$type": "dimension" }
     }
   }
   ```
3. **Define modes as overlays**, not parallel files. Each mode (light, dark, hc-light, hc-dark) overrides only tier-2 tokens. Tier 1 stays mode-agnostic.
4. **Configure Style Dictionary 4** with a transform pipeline per platform:
   ```js
   // sd.config.js
   export default {
     source: ['tokens/**/*.json'],
     platforms: {
       css: {
         transformGroup: 'css',
         buildPath: 'dist/css/',
         files: [{ destination: 'tokens.css', format: 'css/variables', options: { outputReferences: true } }]
       },
       ios:    { transformGroup: 'ios-swift', buildPath: 'dist/ios/',     files: [{ destination: 'Tokens.swift',  format: 'ios-swift/class.swift' }] },
       android:{ transformGroup: 'android',   buildPath: 'dist/android/', files: [{ destination: 'tokens.xml',    format: 'android/resources' }] }
     }
   };
   ```
5. **Bind Figma Variables ↔ JSON** via Tokens Studle sync. Variable Collections map 1:1 to mode overlays.
6. **Lint consumption.** Add Stylelint / ESLint rules forbidding raw hex / rem / px in component CSS. Only `var(--*)` from the generated token sheet is allowed.
7. **Version & release.** Publish `@org/tokens` with SemVer. Breaking = removed/renamed semantic token; minor = added; patch = value change with no API change. Ship a codemod or `oldName -> newName` map for breaking changes.
8. **Validate cross-mode contrast.** CI script computes WCAG ratios for every text-on-surface semantic pair in every mode and fails the build if AA breaks.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Components consuming primitives | Theming and dark mode require code edits | Lint to allow only semantic tokens in component layer |
| One file per theme with copy-pasted values | Drift, missed updates | Mode overlays referencing shared primitives |
| Sass variables alongside DTCG tokens | Two sources of truth | Generate Sass from tokens; never hand-author |
| Naming by appearance (`color-blue-button`) | Breaks under theming | Name by intent (`button-bg-primary`) |
| No machine-readable token format | AI/agent tooling and Figma sync break | Adopt DTCG `$value`/`$type` strictly |
| Skipping `outputReferences: true` | Loses alias chain in CSS output, hurts theming | Enable in Style Dictionary CSS format |

## Output Format
Deliver a token package containing: tier-organized DTCG JSON (`tokens/primitive`, `tokens/semantic`, `tokens/component`, `tokens/modes`), `sd.config.js`, generated outputs per platform, a token reference doc (auto-generated), a CHANGELOG (Keep a Changelog), and a Figma file with Variable Collections matching the mode overlays.

## Authoritative References
- W3C DTCG Format — https://design-tokens.github.io/community-group/format/
- Style Dictionary — https://styledictionary.com/
- Tokens Studio for Figma — https://tokens.studio/
- Figma Variables — https://help.figma.com/hc/en-us/articles/15339657135383
- OKLCH color picker — https://oklch.com/
- Material Design tokens — https://m3.material.io/foundations/design-tokens/overview

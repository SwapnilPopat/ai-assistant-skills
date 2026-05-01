---
name: naming-convention
description: Define and enforce a naming convention for tokens, components, files, and Figma artifacts using a `category-property-variant-state` taxonomy with regex-validated lint rules.
source: https://design-tokens.github.io/community-group/format/
---
# Naming Convention
A single naming contract that makes tokens, components, and assets predictable across Figma, code, and AI-assisted handoff — and is enforceable by lint rather than goodwill.

## When to Use
- Bootstrapping a new design system or merging multiple inherited ones.
- Adopting W3C DTCG tokens and needing a stable taxonomy across primitive / semantic / component tiers.
- Onboarding a new team and reducing review churn over names.
- Setting up automated lint (Stylelint, ESLint, custom Figma plugin) to fail invalid names.
- Producing Figma-to-code parity required by Figma Code Connect.

## Stack Baseline (2026)
| Surface | Convention |
| --- | --- |
| Token taxonomy | `category-property-concept-variant-state` (kebab in CSS, dot in DTCG JSON) |
| Tier prefixes | none for primitive; semantic uses intent words (`action`, `surface`, `text`); component tier prefixes by component name |
| CSS custom properties | `--{category}-{property}-{variant}-{state}` lowercase kebab-case |
| React components | `PascalCase` (`ButtonGroup`), props `camelCase` |
| File names | kebab-case (`button-group.tsx`, `icon-arrow-right-24.svg`) |
| Figma | Pages numbered (`01 Foundations`, `02 Components`); components `Category/Name/Variant`; variants as Component Properties not name suffixes |
| Linters | Stylelint custom rule, ESLint rule, Style Dictionary `name` transforms, Figma plugin (e.g., Tokens Studio validation) |

## Prerequisites
- Decision on token tier model (primitive / semantic / component).
- Vocabulary list of approved categories, properties, concepts, variants, states.
- A linter pipeline already wired into PR checks.

## Instructions
1. **Pick the canonical pattern.** Recommended: `{category}-{property}-{concept}-{variant}-{state}`.
   - `category`: `color`, `space`, `radius`, `font`, `motion`, `elevation`, `size`, `border`.
   - `property`: optional sub-axis (`bg`, `fg`, `border`, `size`, `weight`).
   - `concept`: intent (`action`, `surface`, `text`, `feedback-success`).
   - `variant`: style scope (`primary`, `secondary`, `ghost`).
   - `state`: `default`, `hover`, `active`, `focus`, `disabled`, `selected`.
2. **Use intent, not appearance.** Prefer `color-action-primary-default` over `color-blue-500-button`.
3. **Examples (semantic tier):**
   - `color-surface-default`
   - `color-text-on-surface`
   - `color-action-primary-hover`
   - `space-inset-md`
   - `radius-control-md`
   - `motion-duration-fast`
   - `font-size-body-md`
4. **DTCG JSON form** (dot-separated):
   ```json
   {
     "color": {
       "action": {
         "primary": {
           "default": { "$value": "{color.blue.500}", "$type": "color" },
           "hover":   { "$value": "{color.blue.600}", "$type": "color" }
         }
       }
     }
   }
   ```
5. **Casing rules.**
   - DTCG keys: `lower-camel` or `kebab`, pick one and enforce.
   - CSS output: kebab-case (`--color-action-primary-default`).
   - JS export: camelCase (`colorActionPrimaryDefault`) via Style Dictionary `name/cti/camel`.
6. **Singular vs plural.** Singular for scalar tokens (`color`, `radius`); plural reserved for collection objects (`colors.json`).
7. **Approved abbreviations only.** Maintain a short allow-list: `bg`, `fg`, `md`, `lg`, `xs`, `sm`, `xl`. Reject ad-hoc abbreviations (`btn`, `nav-itm`).
8. **Regex validators.** Add to lint:
   ```js
   // CSS custom property
   const CSS_VAR = /^--[a-z]+(-[a-z0-9]+)+$/;
   // Semantic color token (DTCG dot-path)
   const SEMANTIC_COLOR = /^color\.(surface|text|border|action|feedback)\.[a-z0-9-]+(\.(default|hover|active|focus|disabled|selected))?$/;
   // Component token
   const COMPONENT_TOKEN = /^[a-z][a-z0-9-]*\.[a-z][a-z0-9-]*\.(default|hover|active|focus|disabled|selected)?$/;
   // React component file
   const REACT_FILE = /^[A-Z][A-Za-z0-9]+\.tsx$/;
   // Icon asset
   const ICON_FILE = /^icon-(outline|filled|duotone)-[a-z0-9-]+-(16|20|24|32|40)\.svg$/;
   ```
9. **Figma rules.** Pages numbered for stable sort; components organized as `Category/Name`; *variants belong in Component Properties*, not name suffixes (`Button` with `variant=primary`, not `Button/Primary`).
10. **Deprecation in names.** Prefix deprecated tokens with `_deprecated_` and keep an alias to the replacement until removal.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Names by appearance (`color-blue-button`) | Theming and rebrand break it | Use intent words (`color-action-primary`) |
| Mixed separators (`color_action.primaryHover`) | Tooling and search fail | Pick one separator per surface and lint it |
| Ad-hoc abbreviations | Onboarding tax | Maintain an allow-list and reject others |
| Variants encoded in Figma component name | Code Connect mapping breaks | Use Component Properties for variants |
| State suffix optional | Inconsistent lookup | Require `default` explicitly when applicable |
| No regex enforcement | Drift returns within a quarter | Add lint rules to PR checks |

## Output Format
A naming-convention reference page containing: pattern grammar, vocabulary tables (categories/properties/concepts/variants/states), worked examples per tier, casing rules per surface, abbreviation allow-list, full regex validators, Figma rules, deprecation policy, and lint config snippets ready to copy.

## Authoritative References
- W3C DTCG Format — https://design-tokens.github.io/community-group/format/
- Style Dictionary naming transforms — https://styledictionary.com/reference/hooks/transforms/predefined/
- BEM (historical reference) — https://getbem.com/
- Material Design 3 token names — https://m3.material.io/foundations/design-tokens/overview
- Figma component properties — https://help.figma.com/hc/en-us/articles/5579474826519
- Figma Code Connect — https://www.figma.com/developers/code-connect

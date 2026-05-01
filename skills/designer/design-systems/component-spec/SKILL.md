---
name: component-spec
description: Author an implementation-ready component specification covering anatomy, props, states, tokens, motion, RTL, density, and accessibility — wired to Figma Code Connect and Storybook.
source: https://www.w3.org/WAI/ARIA/apg/
---
# Component Spec
A single source of truth that lets a designer, an engineer, and an AI agent build the same component without ambiguity.

## When to Use
- Promoting a pattern from sandbox/spike into the production library.
- Refactoring a legacy component to consume design tokens or a new theming model.
- Adding a variant, density, or breakpoint behavior that changes the public API.
- Wiring Figma components to code via Figma Code Connect for AI-assisted handoff.
- Establishing a deprecation + migration path for a successor component.

## Stack Baseline (2026)
| Concern | Baseline |
| --- | --- |
| Pattern semantics | ARIA Authoring Practices Guide 1.3, WAI-ARIA 1.3 |
| Design source | Figma with Variables + Code Connect, Tokens Studio sync |
| Docs surface | Storybook 8/9 (CSF3 + MDX), Component Story Format autodocs |
| Visual + interaction QA | Chromatic, Playwright Component Testing, Storybook test runner |
| A11y QA | axe-core 4.10+, jest-axe, NVDA/JAWS/VoiceOver/TalkBack matrix |
| Token contract | W3C DTCG JSON, Style Dictionary 4 component tokens |
| Motion | `prefers-reduced-motion`, Material Motion / Apple HIG timing scales |
| i18n / RTL | CLDR, logical CSS properties (`margin-inline-start`, `padding-block`) |

## Prerequisites
- Approved design with Figma Variables bound (no raw hex / px in the published frame).
- Token contract: list of semantic tokens the component will consume.
- UX research or pattern doc justifying the component's existence vs. an existing one.
- Target frameworks (e.g., React 19, Web Components) and SSR/RSC constraints.

## Instructions
1. **Overview & intent.** State the user problem, when to use, when *not* to use, and the closest related components. Link the originating pattern entry.
2. **Anatomy diagram.** Annotated Figma frame with numbered parts mapped to slot/part names. Each part lists the token(s) it consumes.
3. **API table.** Define props with types, defaults, required, and provenance:
   ```md
   | Prop | Type | Default | Required | Notes |
   | --- | --- | --- | --- | --- |
   | variant | 'primary' \| 'secondary' \| 'ghost' \| 'danger' | 'primary' | no | Maps to `--button-bg-{variant}` token |
   | size | 'sm' \| 'md' \| 'lg' | 'md' | no | Density token group |
   | leadingIcon | ReactNode | — | no | Decorative; set `aria-hidden` |
   | isLoading | boolean | false | no | Replaces label with spinner; preserves width |
   ```
4. **Variants × states matrix.** Cartesian product of variant × size × state (default, hover, focus-visible, active, disabled, loading, error, selected). Every cell needs a Storybook story.
5. **Slots / composition.** Document named slots (`startAdornment`, `endAdornment`, `children`) and which are restricted (e.g., text-only).
6. **Tokens consumed.** Enumerate every semantic token (no primitives). Example:
   ```json
   {
     "button": {
       "primary": {
         "bg":      { "$value": "{color.action.primary.default}",  "$type": "color" },
         "bgHover": { "$value": "{color.action.primary.hover}",    "$type": "color" },
         "fg":      { "$value": "{color.text.on-action}",          "$type": "color" },
         "radius":  { "$value": "{radius.control.md}",             "$type": "dimension" }
       }
     }
   }
   ```
7. **Accessibility contract.** Specify role, accessible name source, required ARIA, keyboard model (tab/shift+tab, Enter/Space, arrow keys per APG), focus order, focus-visible ring token, and SR announcement strings per state.
8. **Motion spec.** Duration + easing tokens for hover/press/loading transitions; honor `prefers-reduced-motion` by collapsing to opacity-only or 0ms.
9. **RTL & i18n.** Mirror direction-aware iconography and use logical properties. Specify which icons must NOT mirror (search, play, brand marks).
10. **Density / breakpoints.** Compact / comfortable / spacious mapping to token groups; per-breakpoint behavior (wrap, truncate, collapse).
11. **Loading / empty / error states.** Each is a first-class state with token, copy, and a11y announcement defined.
12. **Figma Code Connect mapping.** Bind the Figma component to the framework component so prop names match 1:1.
13. **Versioning.** SemVer the component; document API change with a Keep a Changelog entry and codemod (if breaking).

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Hex / px values in spec | Breaks theming and density | Reference semantic tokens only |
| “Disabled” treated as a styling concern | Misses keyboard + AT semantics | Specify `aria-disabled` vs `disabled` and focus behavior |
| One story per variant, none for states | Visual regression and a11y miss states | Story per variant × state cell |
| Icons placed without `aria-hidden` / label | Screen-reader noise or missing name | Document decorative vs meaningful icon contract |
| RTL afterthought | Layout regressions in 30%+ of locales | Mandate logical properties and RTL story from day one |
| No reduced-motion variant | Vestibular harm, EAA risk | Required `prefers-reduced-motion` story + token |

## Output Format
A single MDX page per component containing: overview, anatomy SVG, props table, variants×states matrix, token list, accessibility contract, motion spec, RTL notes, do/don't examples, related components, changelog, and embedded Storybook stories. Cross-link the Figma component and the Code Connect file.

## Authoritative References
- ARIA APG — https://www.w3.org/WAI/ARIA/apg/
- Storybook docs — https://storybook.js.org/docs
- Figma Code Connect — https://www.figma.com/developers/code-connect
- W3C Design Tokens Format — https://design-tokens.github.io/community-group/format/
- Material Design 3 components — https://m3.material.io/components
- Apple Human Interface Guidelines — https://developer.apple.com/design/human-interface-guidelines/
- MDN logical properties — https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_logical_properties_and_values

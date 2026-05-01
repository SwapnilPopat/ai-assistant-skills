---
name: spacing-system
description: Build a token-driven spacing system on a 4 px base with semantic inset/stack/inline tokens, fluid spacing via clamp(), density modes, and optical adjustments tied to typography.
source: https://m3.material.io/foundations/layout/understanding-layout/spacing
---
# Spacing System
A spacing system makes layout predictable and themable. It pairs a primitive scale (raw values) with semantic role tokens (inset, stack, inline, density) that components consume.

## When to Use
- Bootstrapping a design system or eliminating one-off magic numbers.
- Adding density modes (compact/comfortable/spacious) for data-dense UI.
- Introducing fluid spacing across breakpoints to remove jumpy layouts.
- Auditing components for inconsistent padding/margins/gaps.
- Aligning Figma auto-layout values with shipped CSS tokens.

## Stack Baseline (2026)
| Concern | Choice |
|---|---|
| Base unit | 4 px (most product UI); 8 px when typography is also coarser |
| Scale type | Geometric (1.5x or 2x at upper end) for breadth without bloat |
| Tokens | Primitive (`--space-1…`) + semantic (`--space-inset-md`, `--space-stack-lg`) |
| Authoring | Figma Variables, Tokens Studio; Style Dictionary for build |
| Fluid | `clamp(min, preferred, max)` for section/page rhythm |
| Logical | `padding-block`, `margin-inline`, `gap` (Grid/Flex) |
| Density | Token swap via `[data-density]` attribute or theme provider |
| Accessibility | WCAG 2.2 SC 1.4.12 — user spacing overrides must not break layout |

## Prerequisites
- Typography scale chosen so spacing can pair with line-height rhythm.
- Layout grid base unit agreed (4 vs 8).
- Build pipeline that can emit tokens to CSS, iOS, Android.

## Instructions
1. **Pick the base unit and scale**, e.g., 4 px base with t-shirt scale: 0, 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64, 80, 96, 128. Avoid odd values; never invent off-scale numbers.
2. **Layer tokens**: primitives (`--space-1: 4px` … `--space-12: 96px`) feed semantic tokens (`--space-inset-md`, `--space-stack-lg`, `--space-inline-sm`, `--space-section`). Components reference semantic tokens only.
3. **Distinguish spacing roles** — *inset* (inside containers), *stack* (vertical between siblings), *inline* (horizontal between siblings), *gap* (Grid/Flex). Same number, different intent, different token.
4. **Use logical properties** (`padding-block-start`, `margin-inline-end`) so RTL works without overrides.
5. **Add fluid section spacing** with `clamp()` for hero/section rhythm; keep micro-spacing fixed for visual stability.
6. **Define density modes** as token overrides scoped by attribute. Compact reduces inset/stack by one step; spacious increases by one.
7. **Apply optical adjustments** sparingly: icon-adjacent text may need 1-2 px nudge against the grid; icon button hit areas should grow via padding, not visible bounds.
8. **Honor user overrides**: don't fix heights of text containers; allow `line-height`, `letter-spacing`, `word-spacing`, `paragraph-spacing` overrides without clipping (WCAG SC 1.4.12).

```css
:root {
  /* Primitive */
  --space-0: 0; --space-1: 4px; --space-2: 8px; --space-3: 12px;
  --space-4: 16px; --space-5: 20px; --space-6: 24px; --space-8: 32px;
  --space-10: 40px; --space-12: 48px; --space-16: 64px; --space-20: 80px;

  /* Semantic */
  --space-inset-sm: var(--space-2);
  --space-inset-md: var(--space-4);
  --space-inset-lg: var(--space-6);
  --space-stack-md: var(--space-4);
  --space-stack-lg: var(--space-8);
  --space-inline-sm: var(--space-2);
  --space-section:  clamp(2rem, 4vw + 1rem, 5rem); /* fluid */
}

[data-density="compact"] {
  --space-inset-md: var(--space-3);
  --space-stack-md: var(--space-3);
}
[data-density="spacious"] {
  --space-inset-md: var(--space-5);
  --space-stack-md: var(--space-6);
}

.card { padding: var(--space-inset-md); }
.stack > * + * { margin-block-start: var(--space-stack-md); }
.row { display: flex; gap: var(--space-inline-sm); }
.section + .section { margin-block-start: var(--space-section); }
```

**Do**: name by intent, ride a single base unit, use `gap` over margin where possible, scope density via attributes.
**Don't**: ship arbitrary values, use `margin: -1px` hacks, set fixed heights on text, hardcode `padding-left/right` (use `padding-inline`).

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Off-scale magic numbers | System collapses; lint fails | Lock to scale; reject in code review |
| One token for all roles | Hard to retune density | Inset/stack/inline/section tokens |
| Margin-collapsing surprises | Vertical rhythm breaks | Use Flex/Grid `gap` and stack pattern |
| Fixed heights on text containers | Breaks WCAG 1.4.12 spacing | Min-height + content-driven height |
| Padding for hit area not visible | Inconsistent visual size | Adjust hit area via padding; preserve visual |
| `left/right` everywhere | Breaks RTL | Use `inline-start/end` |
| Density via global zoom | Loses control per surface | Scoped `[data-density]` overrides |

## Output Format
Deliver: (1) primitive + semantic token table (CSS, iOS, Android via Style Dictionary), (2) Figma Variables matching tokens, (3) per-component spec showing which semantic tokens it consumes, (4) density variants, (5) RTL verification screenshots, (6) lint rule (Stylelint) banning off-scale values.

## Authoritative References
- Material 3 Spacing — https://m3.material.io/foundations/layout/understanding-layout/spacing
- Apple HIG — Layout — https://developer.apple.com/design/human-interface-guidelines/layout
- WCAG 2.2 SC 1.4.12 Text Spacing — https://www.w3.org/TR/WCAG22/#text-spacing
- W3C Design Tokens Format — https://www.designtokens.org/tr/drafts/format/
- Style Dictionary — https://amzn.github.io/style-dictionary/
- MDN Logical Properties — https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_logical_properties_and_values
- Refactoring UI — https://www.refactoringui.com/

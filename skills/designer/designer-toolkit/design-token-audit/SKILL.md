---
name: design-token-audit
description: Audit design token usage — detect hardcoded values, drift between Figma Variables and code, and produce a governance report with remediation tickets.
---

# Design Token Audit

A repeatable audit that surfaces token drift and converts it into prioritized, owned fixes.

## When to Use

- Pre / post a theme, brand, or rebrand rollout
- Token compliance metric needs a baseline
- Visual QA finds inconsistent color / spacing / type
- After acquiring a codebase or onboarding a vendor
- Quarterly governance ritual for the design system
- Investigating "why does dark mode look wrong"

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Source of truth | Figma Variables (modes for theme / density / brand) |
| Pipeline | Style Dictionary or Tokens Studio → platform outputs |
| Code lint | `stylelint-declaration-strict-value`, custom ESLint rule |
| Figma audit | Library Analytics + Figma REST API scan |
| Diff | `style-dictionary diff` between branches/releases |
| Reporting | Markdown report + Linear epic with sub-tickets |
| Visual regression | Chromatic baseline before/after fix |

## Prerequisites

- Token taxonomy documented (categorical → semantic → component layers)
- Figma Variables published; modes defined (light/dark, density, brand)
- Code consumes tokens via a single import path
- Read access to repo + Figma file via API token
- Owner assigned for the audit (system team) and for remediation (squad leads)

## Instructions

1. **Scope the audit.** Pick: full repo / single product / one theme. Define what counts as a violation (e.g., raw hex outside `tokens/`).
2. **Token audit script (outline).**

   ```bash
   # 1. Pull Figma Variables via API
   node scripts/figma-pull-variables.mjs > .audit/figma-tokens.json

   # 2. Build code tokens
   style-dictionary build --config sd.config.json
   diff -u .audit/figma-tokens.json build/tokens/web/tokens.json > .audit/figma-vs-code.diff

   # 3. Find hardcoded values in source
   rg --json -e '#[0-9a-fA-F]{3,8}\b' src/ | tee .audit/hex-hits.json
   rg --json -e '\b\d+px\b' src/ | tee .audit/px-hits.json

   # 4. Lint
   npx stylelint "src/**/*.{css,scss}" --custom-syntax postcss-scss
   npx eslint "src/**/*.{ts,tsx}" --rule '@ds/no-raw-tokens: error'

   # 5. Report
   node scripts/build-audit-report.mjs > .audit/REPORT.md
   ```

3. **Categorize findings.**

   | Category | Example | Severity |
   | --- | --- | --- |
   | Raw hex / rgb / px in source | `color: #1A73E8` | High |
   | Drift Figma vs code | `space.4 = 16` (Figma) vs `12` (code) | High |
   | Component-level token bypass | Inline style on shared button | Medium |
   | Mode-incomplete tokens | Defined in `light`, missing `dark` | Medium |
   | Deprecated token still used | `color.brand.old` | Low (until removal) |

4. **Govern, don't shame.** Group by squad / file owner via CODEOWNERS; create one Linear epic with sub-tickets per owner. Include the diff snippet and the suggested replacement.
5. **Prevent regression.**
   - CI gate: lint must pass; raw hex outside `tokens/` fails the build
   - PR template asks "any new tokens?"; reviewers required from `@ds-core`
   - Pre-commit hook runs the lint subset
6. **Close the loop.** Re-run the audit after each remediation wave; publish trend (violations / KLOC) on the adoption dashboard.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Figma Variables out of sync with code | Designers and devs diverge silently | Diff in CI; fail on mismatch |
| Audit without owners | Report sits, nothing fixes | CODEOWNERS-driven sub-tickets |
| Linting only new code | Legacy stays broken forever | Baseline file + ratchet down |
| Mode-incomplete tokens | Dark mode breaks | Validate every mode has every token |
| One-off audits | Drift returns | Quarterly cadence + CI gate |
| Token names leak presentation | Renames break consumers | Semantic layer (`color.surface.subtle`) |

## Output Format

- `.audit/REPORT.md` — summary, violations by category and owner, trend
- Linear epic with sub-tickets per owner, severity, and code link
- CI rules merged (`stylelint`, ESLint, build gate)
- Updated dashboard metric: token-compliance %
- Loom (≤5 min) walking owners through findings

## Authoritative References

- https://amzn.github.io/style-dictionary/
- https://tokens.studio/
- https://help.figma.com/hc/en-us/articles/15145364598935-Guide-to-variables-in-Figma
- https://www.designtokens.org/tr/drafts/format/
- https://github.com/AndyOGo/stylelint-declaration-strict-value
- https://bradfrost.com/blog/post/design-tokens-the-pragmatic-introduction/

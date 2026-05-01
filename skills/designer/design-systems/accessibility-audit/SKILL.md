---
name: accessibility-audit
description: Run a WCAG 2.2 AA accessibility audit on a design system component or surface, combining automated tooling with manual + assistive-tech testing, and produce remediation-ready findings.
source: https://www.w3.org/TR/WCAG22/
---
# Accessibility Audit
A prescriptive workflow for auditing UI against WCAG 2.2 AA (with AAA targets where feasible), EAA, and Section 508 — producing findings that engineers can act on without follow-up.

## When to Use
- A new component is entering the library and needs a baseline conformance review.
- A pre-release audit is required before shipping a tokenized theme, multi-brand release, or major refactor.
- A regression suite is being established (axe-core in CI, Storybook a11y addon, Chromatic visual diffs).
- An EAA / Section 508 / public-sector procurement gate must be cleared before launch.
- A user-reported barrier (screen reader, keyboard trap, contrast) must be reproduced and triaged.
- Migrating to forced-colors mode, dark theme, or high-contrast theme variants.

## Stack Baseline (2026)
| Layer | Standard / Tool |
| --- | --- |
| Conformance target | WCAG 2.2 AA (AAA where feasible), EN 301 549 v3.2.1, Section 508 Refresh |
| Regulatory | EAA (effective 28 June 2025), ADA Title II web rule (2026 deadline for large public entities) |
| Patterns | ARIA Authoring Practices Guide (APG) 1.3 |
| Automated | axe-core 4.10+, @axe-core/playwright, Storybook `@storybook/addon-a11y` 8/9, Lighthouse, Pa11y CI |
| Manual aids | ANDI, ARC Toolkit, Accessibility Insights for Web, Polypane |
| Screen readers | NVDA + Firefox/Chrome (Win), JAWS + Chrome (Win), VoiceOver + Safari (macOS/iOS), TalkBack + Chrome (Android) |
| Color / contrast | APCA (WCAG 3 preview) for body text, WCAG 2.x ratio for compliance reporting |
| Visual regression | Chromatic, Percy with forced-colors and dark-mode snapshots |

## Prerequisites
- Component scope, supported browsers/AT matrix, and target conformance level documented.
- Storybook (or equivalent isolated environment) running each variant + state.
- Design tokens for color and focus available so contrast can be checked at the source.
- Test data for empty / loading / error / RTL / long-content states.

## Instructions
1. **Define scope and conformance target.** Pin WCAG version (2.2), level (AA), and any AAA criteria you commit to (e.g., 1.4.6 Contrast Enhanced). List excluded criteria with justification.
2. **Run automated baseline.** Wire axe-core into Storybook and CI. Treat violations as build-failing for `serious` and `critical`:
   ```js
   // .storybook/preview.ts
   import { configureAxe } from '@storybook/addon-a11y';
   export const parameters = {
     a11y: {
       config: { rules: [{ id: 'color-contrast', enabled: true }] },
       options: { runOnly: { type: 'tag', values: ['wcag22aa', 'best-practice'] } }
     }
   };
   ```
3. **Manual keyboard pass.** Tab/Shift+Tab through every interactive element. Verify visible focus (WCAG 2.4.11 / 2.4.13), logical order (2.4.3), no traps (2.1.2), Escape closes overlays, arrow-key patterns match APG.
4. **Screen-reader matrix.** Run NVDA+Firefox, JAWS+Chrome, VoiceOver+Safari (desktop & iOS), TalkBack+Chrome. Record accessible name, role, state announcements, and live-region behavior per AT.
5. **Contrast & non-text.** Verify 4.5:1 (text) / 3:1 (large text, UI components, graphical objects — 1.4.11). Test in light, dark, and `forced-colors: active`. Use APCA Lc 60+ for body as a stretch goal.
6. **Zoom & reflow.** 200% text-only zoom (1.4.4), 400% reflow at 320 CSS px (1.4.10), 1.4.12 text spacing override.
7. **Motion & input.** Respect `prefers-reduced-motion` (2.3.3), target size ≥ 24×24 CSS px (2.5.8 AA, 44×44 AAA), no drag-only operations (2.5.7).
8. **Document each finding** using the template in *Output Format*. Attach repro Storybook URL, AT/browser combo, and proposed fix referencing the design token or APG pattern.
9. **Re-test after fix** and add a regression test (axe rule, jest-axe assertion, or Playwright AT script) so the issue cannot reappear silently.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Treating axe pass as “accessible” | Automation catches ~30–40% of issues | Mandate manual + AT pass for AA sign-off |
| Auditing only the happy path | Loading/error/empty states often violate name/role/contrast rules | Audit every state in Storybook explicitly |
| Custom widgets without APG patterns | Inconsistent SR announcements, broken keyboard model | Map every custom widget to an APG pattern or use a native element |
| Ignoring `forced-colors` mode | Windows High Contrast users see invisible borders/icons | Add `@media (forced-colors: active)` styles + `forced-color-adjust` audits |
| Contrast-checking only against white | Token themes break when re-themed | Check tokens in every theme/mode the system ships |
| Aria-label translated only in English | Localized AT users hear English | Pipe accessible names through i18n the same as visible strings |

## Output Format
Produce an audit report with: scope, conformance target, AT/browser matrix, automated tool versions, and a findings table — `ID | Component | State | WCAG SC | Severity (Critical/Serious/Moderate/Minor) | Evidence (screenshot/video/AT transcript) | Root cause | Recommended fix (token / code / pattern) | Regression test added`. End with a remediation backlog grouped by severity and a sign-off checklist.

## Authoritative References
- WCAG 2.2 — https://www.w3.org/TR/WCAG22/
- ARIA Authoring Practices Guide — https://www.w3.org/WAI/ARIA/apg/
- axe-core rules — https://dequeuniversity.com/rules/axe/
- EN 301 549 — https://www.etsi.org/deliver/etsi_en/301500_301599/301549/
- European Accessibility Act — https://ec.europa.eu/social/main.jsp?catId=1202
- Section 508 — https://www.section508.gov/
- APCA / WCAG 3 contrast — https://www.w3.org/WAI/GL/task-forces/silver/wiki/Visual_Contrast_of_Text_Subgroup

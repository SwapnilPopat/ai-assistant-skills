---
name: design-qa-checklist
description: Build a token-aware design QA checklist covering visual fidelity, accessibility, responsive states, motion, and performance budgets — runnable against staging in under an hour.
---

# Design QA Checklist

A reproducible checklist that turns "does it look right?" into a measurable gate before release.

## When to Use

- Pre-release verification of a feature against design intent
- Auditing an existing flow for system drift or a11y regressions
- Defining a Definition of Done shared by design + engineering
- Onboarding QA or contractors to product-specific design standards
- After a token, theme, or breakpoint change rolls out
- Establishing visual-regression coverage with Chromatic / Storybook

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Spec source of truth | Figma Dev Mode + Code Connect, Variables |
| Component sandbox | Storybook 8/9 |
| Visual regression | Chromatic (or Percy) baselines on PR |
| A11y automation | axe DevTools, Lighthouse, Pa11y CI |
| Contrast / color | APCA + WCAG 2.2 AA, Stark |
| Performance | Lighthouse CI, Core Web Vitals (INP, LCP, CLS) |
| Tracking | Linear bug board with `design-qa` label |

## Prerequisites

- Components published from the design system library (no detached instances on critical paths)
- Tokens exposed via Figma Variables and shipped to code (Style Dictionary or equivalent)
- Staging build with seed data covering empty / loading / error / long-content states
- Target devices and breakpoints agreed (e.g., 360, 768, 1024, 1440)
- Acceptance criteria written into the ticket

## Instructions

Run top-to-bottom against staging. Mark `pass / fail / N/A`; file Linear bug for any fail.

1. **Visual fidelity** — colors resolve to token names (no raw hex), typography matches text styles, radii / shadows / opacity match component spec, icons sized + colored from the system.
2. **Spacing & layout** — 4 / 8 px grid honored, container max-widths respected, no off-grid nudges, no hardcoded margins overriding tokens.
3. **Responsive** — verify at every defined breakpoint + one in-between; check reflow, truncation, image art-direction, and safe areas (notch, dynamic island).
4. **States** — default, hover, focus-visible, active, disabled, loading (skeleton), empty, error, success, read-only, selected. Every interactive element ≥ 24×24 CSS px (WCAG 2.2 §2.5.8) and ≥ 44 px touch.
5. **Accessibility** — focus order matches reading order, visible focus ring meets 3:1 against background, semantic roles correct, form labels programmatic, error messages announced, prefers-reduced-motion honored, contrast APCA Lc ≥ 60 for body text.
6. **Copy & content** — real strings, no truncation on supported locales (test +30 % length for de-DE / fi-FI), pluralization, RTL mirroring, sentence case per voice guide.
7. **Motion** — durations 120–300 ms for UI, easing tokens, no parallax under reduced-motion, no auto-playing motion >5 s without controls.
8. **Performance budget** — LCP < 2.5 s, INP < 200 ms, CLS < 0.1 on mid-tier mobile; image formats AVIF/WebP; no >100 KB hero images.
9. **Telemetry** — analytics events fire with correct payload; experiment flag respected.
10. **Sign-off** — paste checklist result into the PR; Chromatic baseline approved; designer + eng both check the box.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Pixel-peeping ungoverned tokens | False positives, no systemic fix | Compare token names, not hex |
| QA on desktop only | Mobile a11y + perf regress silently | Required device matrix in checklist |
| WCAG AA contrast as the only bar | Misses legibility for thin / colored text | Add APCA Lc thresholds |
| Skipping empty + error states | Worst UX surfaces in production first | Seed data must trigger all states |
| Manual visual diffs each release | Slow, regressions slip | Chromatic baselines blocking PR |
| No owner for "design bug" tickets | Backlog rot | Default assignee = component owner |

## Output Format

- Markdown checklist committed to the repo (`docs/design-qa.md`)
- Per-feature copy attached to the PR with pass/fail
- Linear bugs tagged `design-qa` with screenshots + token references
- Chromatic build link + Lighthouse report attached

## Authoritative References

- https://www.w3.org/TR/WCAG22/
- https://www.w3.org/WAI/WCAG22/quickref/?versions=2.2
- https://git.apcacontrast.com/
- https://help.figma.com/hc/en-us/articles/15023124644247-Guide-to-Dev-Mode
- https://www.chromatic.com/docs/visual-testing/
- https://web.dev/articles/inp

---
name: handoff-spec
description: Produce a tokens-as-source-of-truth handoff using Figma Dev Mode + Code Connect — relative redlines, responsive rules, and a11y annotations that survive contact with code.
---

# Handoff Spec

A handoff format that closes the gap between Figma and production by referencing tokens and components, never raw pixels.

## When to Use

- Shipping a feature to engineering for implementation
- Onboarding an external agency or contractor to your system
- Migrating a flow to a new framework / theme / brand
- Any time "the build doesn't match the design" recurs
- Localization or RTL rollout needs explicit rules
- Accessibility annotations must accompany visual specs

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Spec source | Figma Dev Mode + Code Connect mappings |
| Token pipeline | Figma Variables → Style Dictionary → platform outputs |
| Component reference | Storybook 8/9 with a11y addon |
| Annotations | Figma Annotations + a11y plugin (Stark / Include) |
| Asset export | SVG via Dev Mode, AVIF/WebP for raster |
| Versioning | Figma Branching (replaces Abstract), SemVer for system |
| Tracking | Linear ticket linked to Figma frame URL |

## Prerequisites

- Components consumed from the published library; no detached instances on shipped frames
- Tokens defined in Figma Variables and mirrored in code (token names match)
- Code Connect mappings exist for components used in the flow
- Naming convention enforced (frame names = route names; layers BEM-ish or system-aligned)
- All states designed (default, hover, focus, active, disabled, loading, empty, error, success)

## Instructions

1. **Scope the handoff.** One Figma page per feature; sections: *Flow*, *Screens*, *Components in use*, *States*, *Responsive*, *Motion*, *A11y*, *Open questions*.
2. **Use relative redlines, not pixel pinpoints.** Spec spacing as token references (`space.4`, `space.6`) and rules ("16 px gap, vertical center") that survive width changes. Never paste hex codes.
3. **Link Code Connect.** Each component instance shows the live code snippet (`<Button intent="primary" size="md">`) in Dev Mode. Verify import paths resolve in repo.
4. **Handoff checklist (paste into the ticket):**
   - [ ] Frame named after route / screen
   - [ ] Components from published library (Library Analytics confirms)
   - [ ] Tokens via Variables; no raw values
   - [ ] All 9 states present
   - [ ] Responsive rules at each breakpoint (360 / 768 / 1024 / 1440)
   - [ ] Motion: duration, easing token, reduced-motion fallback
   - [ ] A11y annotations: heading order, landmarks, alt text, focus order, label-for, ARIA only when needed
   - [ ] Copy reviewed by content; localization length tested
   - [ ] Assets exported (SVG icons, AVIF/WebP imagery)
   - [ ] Telemetry events listed
   - [ ] Open questions logged
5. **Annotate accessibility inline.** Use Figma Annotations to mark heading levels, landmarks, focus order arrows, alt text, and reduced-motion fallbacks. WCAG 2.2 § references where applicable.
6. **Responsive notes as rules, not screenshots.** "Stack at <768; primary action sticks to bottom on mobile; max content width 1200." Demonstrate with one example per breakpoint, not every frame.
7. **Sign-off.** Eng owner reviews in Dev Mode, designer answers open questions in-thread, then ticket moves to *Ready for Dev*.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Pixel-pinned redlines | Break on every width / theme change | Token references + relative rules |
| Hex codes in spec | Drift between design and code | Variables only; lint hex in repo |
| Detached instances | Lose system updates silently | Library Analytics audit before handoff |
| Missing states | Devs invent loading / error UX | 9-state grid required in checklist |
| A11y as afterthought | Costly retrofit, legal risk | Annotations inline with visuals |
| Asset zip dropped in Slack | Untracked, stale within a sprint | Export from Dev Mode at build time |

## Output Format

- Figma page with Flow / Screens / States / Responsive / Motion / A11y sections
- Linear ticket with handoff checklist + Figma deep link
- Code Connect snippets verified in Storybook
- Token diff (if any added) in the design-system PR
- Loom walkthrough (≤5 min) attached for async devs

## Authoritative References

- https://help.figma.com/hc/en-us/articles/15023124644247-Guide-to-Dev-Mode
- https://www.figma.com/code-connect-docs/
- https://help.figma.com/hc/en-us/articles/15145364598935-Guide-to-variables-in-Figma
- https://amzn.github.io/style-dictionary/
- https://www.w3.org/TR/WCAG22/
- https://www.figma.com/blog/introducing-branching/

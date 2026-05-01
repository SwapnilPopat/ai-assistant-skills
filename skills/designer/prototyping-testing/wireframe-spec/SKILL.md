---
name: wireframe-spec
description: Specify lo/mid-fi wireframes with content priority, component placement, state coverage, responsive notes, and an annotation legend that bridges to component spec.
---
# Wireframe Spec
A wireframe is a structural contract — content priority, behavior, and edge states — not a low-resolution mock.

## When to Use
- Translating a validated user flow into screen-level structure.
- Aligning PM, content, and engineering before visual design.
- Documenting responsive and state behavior for hand-off.
- Creating a reusable template for a new screen archetype.
- Fixing ambiguity that caused rework in the last sprint.

## Stack Baseline (2026)
- **Authoring:** Figma with Variables (tokens, themes), Variants (component states), Auto Layout, Dev Mode + Code Connect for component mapping.
- **Loose ideation:** FigJam, paper.
- **Hand-off:** Storybook 8/9 stories per state; Chromatic for visual regression.
- **Content:** real strings from CMS, pluralization, RTL samples, long-name and empty cases.
- **Responsive baseline:** breakpoints aligned to design system (e.g., 360 / 768 / 1024 / 1440); container queries where supported.

## Prerequisites
- Approved user flow and scenario.
- Content model and copy (or a content designer engaged).
- Design tokens and component library available.
- Known data shape (API contract or fixture).

## Instructions
1. **Set the structural skeleton.** Header, navigation, primary content, supporting content, footer. Decide what is fixed vs scroll.
2. **Prioritize content** with a 1–2–3 hierarchy per region: must-see, supporting, deferred. Defer is hidden behind disclosure or off-screen at small breakpoints.
3. **Place components from the library** — never reinvent. Annotate which library token/variant is used.
4. **Specify all states for every component:**
   | State | Required note |
   |---|---|
   | Empty | Copy, illustration, primary action |
   | Loading | Skeleton spec, timeout fallback |
   | Partial | Pagination, lazy load trigger |
   | Error | Error type, recovery action, copy |
   | Success | Confirmation pattern, dismissal |
   | Disabled | Reason copy, re-enable trigger |
5. **Annotate responsive behavior** per breakpoint: stacking order, hidden elements, container queries, touch target sizes (≥24×24 CSS px per WCAG 2.2 SC 2.5.8; aim for 44×44).
6. **Use the annotation legend** consistently:
   - 🅘 Interaction (event, state change, navigation target)
   - 🅒 Content (source, max length, i18n note)
   - 🅓 Data (API field, format, fallback)
   - 🅔 Edge state (empty/loading/error/partial)
   - 🅐 Accessibility (role, label, focus order, announcement)
   - 🅡 Responsive (breakpoint behavior)
7. **Bridge to component spec.** Every annotated component links to its Storybook story or design-system page; do not redefine props in the wireframe.
8. **Mark open questions** inline with `❓` and an owner; resolve before hand-off.
9. **Review** with engineering, content, accessibility, and PM. Get explicit sign-off recorded in the file.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Lorem ipsum content | Hides truncation, wrap, i18n bugs | Use real or realistic long strings |
| Happy state only | Empty/error/loading discovered in QA | Specify all six states up front |
| Reinvented components | Drift from the design system | Use library Variants; extend via tokens |
| Pixel mocks called "wireframes" | Visual debate blocks structural review | Keep lo/mid-fi until structure is signed off |
| No responsive notes | Engineering guesses breakpoints | Annotate per defined breakpoint |
| Accessibility added later | Roles/labels retrofitted as bugs | Annotate role/label/focus from day 1 |
| No link to component spec | Duplicate, conflicting source of truth | Link to Storybook/design-system page |

## Output Format
Wireframe file containing: screen frames per breakpoint, all six states per component, annotation legend, links to library components and Storybook stories, open-question list with owners, and a sign-off block.

## Authoritative References
- https://help.figma.com/hc/en-us/articles/360039238474-Guide-to-auto-layout
- https://www.figma.com/dev-mode/
- https://storybook.js.org/docs/writing-stories
- https://www.w3.org/TR/WCAG22/#target-size-minimum
- https://www.nngroup.com/articles/ux-deliverables/
- https://www.designsystems.com/

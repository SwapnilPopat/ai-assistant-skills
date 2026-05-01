---
name: visual-hierarchy
description: Engineer scannable interfaces by ranking information with size, weight, color, spacing, and position — grounded in Gestalt, F/Z scanning, and one-primary-action discipline.
source: https://www.nngroup.com/articles/visual-hierarchy-ux-definition/
---
# Visual Hierarchy
Visual hierarchy is the explicit ranking of information so the eye lands on what matters first, second, third — every time, regardless of device, language, or assistive tech.

## When to Use
- Designing a new screen or marketing page that must convert or inform.
- Auditing a screen that "feels busy" or has unclear primary action.
- Reviewing forms, dashboards, and empty/error states for scanability.
- Verifying that visual hierarchy matches semantic (heading) hierarchy.
- Tuning hierarchy for accessibility (zoom, screen reader, reduced motion).

## Stack Baseline (2026)
| Concern | Choice |
|---|---|
| Variables | Size, weight, color/contrast, spacing, position, density, motion |
| Frameworks | Gestalt (proximity, similarity, closure, common region), AIDA, F/Z patterns |
| Heading order | Semantic `<h1>`–`<h6>` matches visual order; one `<h1>` per view |
| Focus | Distinct focus ring (`:focus-visible`); never remove |
| Motion | Subtle entrance for primary; honor `prefers-reduced-motion` |
| Testing | 5-second test, squint test, eye-tracking heuristics, screen-reader linearization |
| Tokens | Consume typography + spacing + color tokens; don't redefine |

## Prerequisites
- Typography, spacing, and color systems defined.
- Clear product priority: what is the *one* primary action of this view?
- Real content, not placeholders.

## Instructions
1. **State the priority list before you design.** "On this screen, users must (1) X, (2) Y, may also (3) Z." Hierarchy serves that list.
2. **Use multiple cues, not one.** Combine size + weight + color *or* spacing + position. A single cue is fragile across themes and accessibility settings.
3. **Reserve high contrast and saturated color** for the primary action and critical status. Everything else lives in calmer tones.
4. **Apply Gestalt principles**: proximity to group, similarity to typify, common region (cards/dividers) to bound, alignment to relate.
5. **Match semantic to visual hierarchy.** Don't downsize an `<h1>` for layout — use `<h1>` and restyle, or use a `<p>` with display class. Screen-reader users navigate headings.
6. **Respect reading patterns**: F-pattern for text-heavy lists/search results; Z-pattern for marketing hero with single CTA; layered cards for dashboards. Place the primary CTA on the natural exit of the gaze.
7. **One primary action per view.** Demote alternatives to ghost/tertiary or move to secondary surfaces. Two equal CTAs = no primary.
8. **Design empty, loading, error, and partial states** with the same hierarchy discipline; users spend real time there.
9. **Verify with a squint test and 5-second test.** Blur or 5-second exposure should leave users able to recall the primary takeaway and action.
10. **Audit accessibility**: focus order matches visual order, contrast meets WCAG AA, hierarchy survives 200% zoom and Windows High Contrast.

```html
<!-- Hero with one primary CTA, F/Z aware -->
<section class="hero">
  <h1 class="display">Ship faster with confidence</h1>
  <p class="lede">Automated checks, one-click rollbacks, zero-config previews.</p>
  <div class="actions">
    <a class="btn btn-primary" href="/start">Start free</a>
    <a class="btn btn-ghost"   href="/demo">Watch 2-min demo</a>
  </div>
</section>
```

```css
.hero { display: grid; gap: var(--space-stack-lg); max-inline-size: 65ch; }
.display { font-size: var(--fs-display); line-height: var(--lh-tight); text-wrap: balance; }
.lede    { font-size: var(--fs-h3); color: var(--color-fg-muted); text-wrap: pretty; }
.actions { display: flex; gap: var(--space-inline-sm); flex-wrap: wrap; }
.btn-primary { background: var(--color-accent); color: var(--color-accent-on); font-weight: 600; }
.btn-ghost   { background: transparent; color: var(--color-fg); }
.btn:focus-visible { outline: 2px solid var(--color-accent); outline-offset: 3px; }

@media (prefers-reduced-motion: no-preference) {
  .hero > * { animation: rise .4s ease both; }
  .hero > *:nth-child(2) { animation-delay: .08s; }
  .hero > *:nth-child(3) { animation-delay: .16s; }
}
@keyframes rise { from { opacity: 0; transform: translateY(8px); } }
```

**Do**: rank ruthlessly, use ~1.5× size jumps for distinction, isolate the primary, align to a grid, keep semantic headings honest.
**Don't**: ship two equal CTAs, encode hierarchy in color alone, remove focus rings, decorate above-the-fold with competing visuals.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Two equal primary CTAs | User stalls; conversion drops | One primary, others ghost/tertiary |
| Same size, different weight only | Distinction collapses at small sizes | Combine size + weight (and/or color) |
| Hierarchy by color only | Fails for CVD and dark-mode tuning | Add size/weight/spacing redundancy |
| Visual ≠ semantic order | Screen-reader users get a different story | Match heading order to visual rank |
| No empty/error hierarchy | States feel broken | Apply same priority discipline |
| Removed focus outline | Keyboard users get lost | `:focus-visible` ring with 3 px offset |
| Decorative motion competes with CTA | Eye drifts away from action | Subtle, sequenced; respect reduced-motion |
| Hero with five "hero" elements | Nothing is primary | Cut to one focal point |

## Output Format
Deliver: (1) priority list per view (≤3 ranks), (2) annotated mock with hierarchy cues called out (size/weight/color/space/position), (3) state matrix (default/empty/loading/error) with hierarchy preserved, (4) accessibility audit (heading order, focus order, contrast, 200% zoom), (5) 5-second-test plan and success criterion.

## Authoritative References
- NN/g — Visual Hierarchy in UX — https://www.nngroup.com/articles/visual-hierarchy-ux-definition/
- NN/g — F-Shaped Pattern — https://www.nngroup.com/articles/f-shaped-pattern-reading-web-content/
- Interaction Design Foundation — Gestalt principles — https://www.interaction-design.org/literature/topics/gestalt-principles
- Refactoring UI — https://www.refactoringui.com/
- WCAG 2.2 (focus, contrast, headings) — https://www.w3.org/TR/WCAG22/
- Material 3 — Emphasis & hierarchy — https://m3.material.io/foundations/content-design/style-guide/hierarchy
- Apple HIG — https://developer.apple.com/design/human-interface-guidelines/

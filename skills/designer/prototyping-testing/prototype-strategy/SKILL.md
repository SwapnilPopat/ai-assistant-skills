---
name: prototype-strategy
description: Pick the cheapest prototype fidelity that answers the design question, choosing across paper, lo-fi, mid-fi, hi-fi, motion, and coded prototypes.
---
# Prototype Strategy
A decision framework that trades fidelity for speed, anchored on what you need to learn — not on what looks impressive.

## When to Use
- Beginning a design cycle and unsure how much polish is justified.
- Stakeholders asking for hi-fi when a sketch would answer the question.
- Preparing for usability testing, sales demo, or engineering hand-off.
- Validating a complex motion, gesture, or data interaction.
- Choosing between throwaway exploration and an evolutionary build.

## Stack Baseline (2026)
- **Static & basic flows:** Figma (Variables for theming/data, Variants for component states, prototype mode for transitions, Dev Mode + Code Connect for hand-off).
- **Loose ideation:** FigJam, paper, whiteboard.
- **Advanced motion / gesture / sensors:** ProtoPie, Origami Studio, Framer (with code components), Rive (state-machine micro-interactions).
- **Coded prototypes:** Storybook 8/9 + Chromatic for component states/visual regression; Next.js/Vite scratch app for full-fidelity coded flows.
- **AI-assisted:** v0, Cursor, Figma Make for hi-fi scaffolds — verified against design tokens.

## Prerequisites
- Written learning goal: "By Friday I need to know whether ___."
- Audience identified (self, team, users, stakeholders, engineers).
- Time budget and number of iterations expected.
- Access to realistic content/data — not lorem ipsum for content-heavy flows.

## Instructions
1. **Write the question first.** Examples:
   - "Is the IA discoverable?" → lo-fi clickable.
   - "Does the gesture feel right?" → ProtoPie/Origami on device.
   - "Will this scale across 12 component states?" → Storybook coded.
2. **Pick fidelity from the matrix:**
   | Fidelity | Best for | Time | Tools | Risk if over-used |
   |---|---|---|---|---|
   | Paper / sketch | Concept, IA, flow | Minutes | Pen, FigJam | None |
   | Lo-fi wireframe | Layout, hierarchy | Hours | Figma | Mistaken for final |
   | Mid-fi | Content, interaction logic | 1–2 days | Figma + Variables | Stakeholder polish drift |
   | Hi-fi visual | Brand, comprehension, sales | Days | Figma | Treated as build-ready |
   | Motion / gesture | Feel, timing, transitions | Days | ProtoPie, Origami, Rive | Hard to maintain |
   | Coded | Real data, edge states, perf | Days–weeks | Storybook, Next.js | Sunk-cost trap |
3. **Choose throwaway vs evolutionary.** Throwaway when learning is the goal; evolutionary only when the artifact will become production (then enforce token + component parity from day 1).
4. **Constrain scope.** One flow, one persona, one device per prototype. Stub everything else.
5. **Use real-ish data.** Long names, empty states, error states, RTL where applicable.
6. **Bake in instrumentation hooks** for coded prototypes (event names match production analytics spec).
7. **Decide hand-off path:** Figma Dev Mode + Code Connect mapping to existing components; or Storybook story as the source of truth.
8. **Set a kill criterion.** If after N iterations the question isn't answered, change the method (move to user testing or coded spike).

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Hi-fi too early | Locks in details before the idea is right | Start at the lowest fidelity that answers the question |
| Polished prototype mistaken for spec | Engineers ship the prototype's bugs | Label fidelity; pair with written spec |
| Motion-only prototype with no static spec | Tokens/states get lost | Always export states + tokens alongside |
| Reinventing components in the prototype | Drift from the design system | Use library components; extend via Variants |
| Lorem ipsum content | Hides truncation and i18n bugs | Use realistic, long, and edge-case content |
| Coded prototype turning into production | Tech debt born unmanaged | Treat as throwaway or commit to evolutionary rules |
| One device tested | Responsive/touch issues missed | Prototype primary + one secondary breakpoint |

## Output Format
A 1-page strategy note: learning goal, chosen fidelity (with rationale), tool, scope, data plan, hand-off path, kill criterion, and link to the prototype file.

## Authoritative References
- https://www.nngroup.com/articles/ux-prototypes-low-fidelity-vs-high-fidelity/
- https://help.figma.com/hc/en-us/categories/360002051613-Prototyping
- https://www.figma.com/dev-mode/
- https://help.protopie.io/
- https://storybook.js.org/docs
- https://rive.app/docs

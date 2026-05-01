---
name: user-flow-diagram
description: Diagram user flows with actors, entry points, decisions, and error paths using Mermaid or Lucidchart, with swimlanes that separate user, system, and third-party actions.
---
# User Flow Diagram
A flow is the contract between research, design, and engineering — it makes branches, edge cases, and system actions impossible to ignore.

## When to Use
- Scoping a new feature before wireframing.
- Auditing a legacy flow for branch and error coverage.
- Aligning design, engineering, and PM on decision points.
- Hand-off input to test-scenario and instrumentation specs.
- Documenting an accessibility or compliance journey (SCA, consent, login).

## Stack Baseline (2026)
- **Diagramming:** Mermaid (in-repo, version-controlled) for engineering-facing flows; Lucidchart, FigJam, Whimsical for collaborative whiteboarding.
- **Linkage:** Figma frame links per node; Linear/Jira ticket IDs on decisions.
- **Companion artifacts:** journey map (emotion + time), service blueprint (backstage actions), state machine for component-level logic.

## Prerequisites
- Research-validated user goal and persona.
- List of actors (user roles, system, third-party services).
- Inventory of states the system can be in (auth, plan, locale, device).
- Known edge and error cases from analytics or support tickets.

## Instructions
1. **Identify actors** and create a swimlane per actor: User, Client app, Backend, Third-party (e.g., payment, IdP), Support.
2. **Pin the entry point and the goal.** Every flow has at least one entry trigger and one or more terminal outcomes (success, abandon, error).
3. **Use a consistent shape legend:**
   - Oval = start/end
   - Rectangle = action/screen
   - Diamond = decision
   - Parallelogram = input/output
   - Hexagon = async/system event
   - Dashed arrow = error/recovery path
4. **Cover three path classes for every flow:** Happy, Edge (valid but uncommon), Error (invalid input, timeout, third-party failure).
5. **Author in Mermaid for code-near artifacts:**
   ```mermaid
   flowchart TD
     A([Start: tap Pay]) --> B{Signed in?}
     B -- No --> C[Show login] --> D{Auth ok?}
     D -- No --> E[[Error: invalid credentials]] -.-> C
     D -- Yes --> F
     B -- Yes --> F[Review order]
     F --> G{Stock available?}
     G -- No --> H[[Out of stock]] -.-> F
     G -- Yes --> I[Charge card]
     I --> J{3DS required?}
     J -- Yes --> K[3DS challenge] --> L
     J -- No --> L{Charge ok?}
     L -- No --> M[[Payment failed]] -.-> F
     L -- Yes --> N([Order confirmed])
   ```
6. **Annotate decisions** with the data that drives them (feature flag, plan tier, locale) so engineering knows the source of truth.
7. **Link nodes** to Figma frames and analytics event names — the flow becomes the index for the rest of the spec.
8. **Validate with engineering** on system events and async behavior; with research on real abandonment points.
9. **Version the diagram** alongside the spec; date and changelog at the top.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Happy path only | Edge cases discovered in production | Always draw error and edge paths |
| One swimlane for everyone | Hides system vs user responsibility | Lane per actor |
| Decisions without data source | Engineering guesses or hard-codes | Annotate the driving signal |
| Whiteboard photo as the artifact | Can't diff or version | Author in Mermaid or Lucid; commit |
| No terminal states | Open-ended flow, untestable | Every branch resolves to success/abandon/error |
| Mixing component logic with user flow | Diagram becomes unreadable | Split: user flow vs state machine |
| No links to screens or events | Spec drifts from reality | Link every node to Figma + analytics |

## Output Format
A flow document with: title, persona, entry trigger, swimlanes, Mermaid (or Lucid embed) of happy + edge + error paths, decision annotations, links to screens and events, and changelog.

## Authoritative References
- https://mermaid.js.org/syntax/flowchart.html
- https://www.nngroup.com/articles/ux-mapping-cheat-sheet/
- https://www.lucidchart.com/pages/uml-activity-diagram
- https://www.nngroup.com/articles/journey-mapping-101/
- https://www.nngroup.com/articles/service-blueprints-definition/

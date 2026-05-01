---
name: experience-map
description: Build an org-agnostic experience map of an end-to-end ecosystem — distinct from a single-user journey map and from a service blueprint — to expose system-level gaps and moments that matter.
---
# Experience Map
An experience map describes *the world the customer lives in*, not one user's session. Use it when the system, not the screen, is the unit of design.

## When to Use
- Multi-channel, multi-actor ecosystems (omnichannel, B2B2C, marketplaces).
- Onboarding a new team to the full landscape before scoping work.
- Identifying gaps *between* products, teams, or vendors.
- Pre-cursor to service blueprinting or journey mapping.
- Strategic planning for platform, ecosystem, or category moves.
- Post-incident or post-research synthesis across surfaces.

## Stack Baseline (2026)
| Layer | Tool / Framework |
|---|---|
| Map type | Experience map (org-agnostic) vs Journey map (one persona, one scenario) vs Service blueprint (frontstage/backstage/support) |
| Method | Adaptive Path / Kalbach *Mapping Experiences* |
| Job lens | JTBD job steps as horizontal phases |
| Emotion | Sentiment line, quotes from research |
| Workspace | FigJam, Miro, Mural |
| Evidence | Research repo (Dovetail, Notably), analytics (Amplitude) |
| Hand-off | Service blueprint when a team owns a service end-to-end |

## Prerequisites
- Defined scope (which actor, which job, which channels).
- Research base: ≥6 interviews, ≥1 contextual inquiry, support/analytics data.
- Stakeholders from each touchpoint owner (marketing, product, support, ops).
- A single map owner; co-creation workshop scheduled.

## Instructions
1. **Pick the map type deliberately.** Experience map = ecosystem, persona-light. Journey map = one persona × one scenario. Service blueprint = adds frontstage/backstage/support swimlanes for an owned service. Document the choice.
2. **Define columns (phases).** Use JTBD job steps or lifecycle stages: e.g., *Trigger → Consider → Onboard → Use → Renew → Advocate / Churn*. Time flows left to right.
3. **Define rows (swimlanes).** Standard set: User goal · User actions · Touchpoints · Channels · Thoughts · Emotions (sentiment line) · Pain points · Opportunities. For service blueprint variant add: Frontstage actors · Backstage actors · Support processes · Systems of record.
4. **Populate from evidence only.** Each cell links to a research clip, ticket, or metric. No assumptions without a `?` flag.
5. **Draw the sentiment line** across the bottom; mark *moments of truth* (high-impact emotional inflection points).
6. **Mark gaps and seams** where ownership changes hands (team A → team B). Seams are where experience usually breaks.
7. **Extract opportunities** at each pain point; feed into the Opportunity Solution Tree, not directly into a backlog.
8. **Validate** with 3 customers and 1 frontline employee (support / sales). Revise.
9. **Publish & maintain.** Versioned, dated, owner named. Re-baseline annually or after a major launch.

### Column / Row Schema
```
Phases →   Trigger | Consider | Onboard | Use | Renew | Advocate
Goal
Actions
Touchpoints
Channels
Thoughts
Emotion (▲▼ line)
Pains
Opportunities
[Blueprint add-ons]
Frontstage
Backstage
Support
Systems
```

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Confusing map types | Wrong tool for the question | Pick deliberately; label the artifact |
| Persona-of-one fiction | Map collapses into anecdote | Keep experience map persona-light; cite multiple sources per cell |
| No emotion / sentiment line | Misses moments of truth | Required row; mark inflection points |
| Built without frontline staff | Blind to backstage reality | Co-create with support, ops, sales |
| Ships once, never updated | Becomes wall art | Owner + annual re-baseline |
| Jumps to solutions in cells | Skips opportunity framing | Pains and opportunities live in separate rows |

## Output Format
- High-resolution map (FigJam/Miro export) + PDF.
- `experience-map.md`: scope, method, evidence index, top 5 moments of truth, top 10 opportunities, owner, next review.
- Linked research clips and metrics per cell.

## Authoritative References
- Jim Kalbach — *Mapping Experiences* (O'Reilly): https://www.oreilly.com/library/view/mapping-experiences-2nd/9781492076629/
- NN/g — Journey Mapping 101: https://www.nngroup.com/articles/journey-mapping-101/
- NN/g — Service Blueprints Definition: https://www.nngroup.com/articles/service-blueprints-definition/
- This is Service Design Doing — Methods: https://www.thisisservicedesigndoing.com/methods
- IDEO — Design Kit (journey/experience methods): https://www.designkit.org/methods

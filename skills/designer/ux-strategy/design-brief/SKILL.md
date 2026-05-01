---
name: design-brief
description: Author a one-page design brief that locks problem, audience, measurable success, constraints, non-goals, and definition of done before work starts.
---
# Design Brief
The contract between sponsor and design team. If the brief cannot be defended in one page, the project is not ready to start.

## When to Use
- Kicking off a new initiative, epic, or redesign.
- Re-scoping a project that has drifted.
- Onboarding a new designer, agency, or vendor.
- Before requesting research, engineering, or budget approval.
- Resolving stakeholder disagreement about *what* the work is.
- As the front matter of any RFP or SOW.

## Stack Baseline (2026)
| Layer | Tool / Framework |
|---|---|
| Problem framing | JTBD, Strategyzer Value Proposition Canvas |
| Success | OKRs (Doerr), Goal-Signal-Metric (Google HEART) |
| Prioritization | RICE / ICE for option sizing |
| Risk | Pre-mortem, assumption mapping (Bland) |
| Authoring | Notion / Coda / Confluence one-pager |
| Visualization | Miro / FigJam for stakeholder review |
| Decision log | ADR-style design decision records |

## Prerequisites
- Named *single accountable sponsor* (not a committee).
- Evidence of the problem (research clip, metric, support theme).
- Strategic context: which company OKR or bet this serves.
- Rough timeline window and known hard constraints (legal, platform, budget).

## Instructions
1. **Problem.** 2-3 sentences. Who is hurting, when, and what does it cost them and the business? Cite evidence.
2. **Audience.** Primary persona / segment, secondary, and explicitly *out of audience*. Link to research.
3. **Success criteria.** Measurable. Each criterion = `Goal → Signal → Metric → Target → Guardrail`. At least one user metric and one business metric. No vanity counts.
4. **Constraints.** Technical, legal/regulatory, brand, platform, budget, timeline. State each as a hard line, not a preference.
5. **Non-goals.** Explicit list of what this project will *not* do or solve. This is the most-skipped, highest-leverage section.
6. **Risks & assumptions.** Pre-mortem the top 5. For each: likelihood, impact, leading indicator, mitigation, owner.
7. **Stakeholders.** Sponsor (A), team (R), consulted, informed — RACI in one row each.
8. **Timeline.** Discovery / definition / delivery milestones with decision gates, not Gantt detail.
9. **Definition of Done.** Shippable artifacts, quality bar (a11y AA, perf budgets, telemetry instrumented), launch criteria, and post-launch review date.
10. **Sign-off.** Sponsor signature + date. Re-sign if scope changes by >20%.

### Brief Template (copy verbatim)
```
# <Project> — Design Brief
Problem:
Audience (in / out):
Success (Goal → Signal → Metric → Target → Guardrail):
Constraints:
Non-goals:
Risks & assumptions:
Stakeholders (RACI):
Timeline & gates:
Definition of Done:
Sponsor / date:
```

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Solution disguised as problem | Pre-commits the team to one answer | Rewrite problem in user pain + business cost terms |
| Unmeasurable success | "Improve experience" cannot be falsified | Force a number and a guardrail |
| Missing non-goals | Scope creeps silently | Require ≥3 explicit non-goals signed by sponsor |
| Committee sponsorship | No one can decide | One accountable name; others are Consulted |
| Brief written after work began | Becomes post-hoc justification | Block kickoff until sponsor signs |
| Risks listed without owners | Risk register is theater | Each risk has a name and a leading indicator |

## Output Format
- `design-brief.md` — single page, sections above, ≤800 words.
- Linked: research evidence, metric definitions, RACI, timeline.
- Versioned in repo or workspace; changes require sponsor re-sign.

## Authoritative References
- John Doerr — Measure What Matters (OKRs): https://www.whatmatters.com/
- Google — HEART framework: https://research.google/pubs/pub36299/
- David Bland — Testing Business Ideas / assumption mapping: https://www.testingbusinessideas.com/
- Strategyzer — Value Proposition Canvas: https://www.strategyzer.com/library/the-value-proposition-canvas
- Atlassian — Project Poster (one-page brief): https://www.atlassian.com/team-playbook/plays/project-poster

---
name: team-workflow
description: A design-as-product workflow — intake, triage, design, review, handoff, measure — on Linear with WIP limits, async standups, and a backlog discipline that prevents thrash.
---

# Team Workflow

An end-to-end operating model for a design team that ships predictably without becoming an order-taker.

## When to Use

- Design is buried in ad-hoc requests; no clear prioritization
- Capacity questions ("can we take this on?") have no data
- Cross-squad designers duplicate or contradict each other
- Onboarding new designers who need a single map of "how we work"
- Leadership wants throughput / outcome metrics
- Distributed team needs async defaults

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Work tracking | Linear (or Jira) with `design` project |
| Canvas + library | Figma (Branching, Variables, Library Analytics) |
| Knowledge base | Notion structured per Diátaxis (tutorial / how-to / reference / explanation) |
| Async standup | Slack `#design-standup` daily prompt or Loom |
| Sync rituals | Weekly crit, biweekly review, monthly retro |
| Research repo | Dovetail or Notion ResearchOps |
| Comms | Slack channels per squad + `#design-help` |

## Prerequisites

- Single intake form (Linear template) — no DMs, no hallway requests
- Defined roles: design lead, designers, design-system owner, ResearchOps
- Capacity model: 70 % project, 20 % system / quality, 10 % learning
- Definition of Ready and Definition of Done published
- WIP limit per designer (recommend 2 active, 1 in review)

## Instructions

1. **Intake → Triage.** Every request enters via the Linear template (problem, audience, success metric, urgency, link to brief). Triage twice weekly: design lead labels `discovery`, `design`, `system`, or `decline-with-reason`.
2. **Backlog discipline.** Score by RICE or weighted shortest job first; WIP-limited columns: `Backlog` → `Discovery` → `Design` → `Review` → `Handoff` → `Live` → `Measure`. Pull, don't push.
3. **Design-as-product.** Treat the design system as a product with its own roadmap, customers (squads), changelog, and SLAs. System team uses the same workflow.
4. **Async standup.** Daily Slack prompt: *yesterday / today / blockers / asks*. Sync standups only when blockers cluster.
5. **Rituals (calendar holds):**
   - Weekly **critique** (45 min) — see `design-critique` skill
   - Biweekly **design review** — see `design-review-process` skill
   - Monthly **system office hours** — squads bring contributions / questions
   - Monthly **retro** — process improvements logged in Notion with owners
   - Quarterly **show & tell** — outcomes (not mockups) to wider org
6. **Handoff + measure.** Use `handoff-spec` skill for delivery; the ticket is not closed until post-launch metrics (adoption, task success, INP, NPS, support tickets) are reviewed at +30 days.
7. **Capacity & forecasting.** Maintain a rolling 4-week capacity board; new requests beyond capacity get a *not now* with the next review date — never a silent backlog rot.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Multiple intake channels | Lost work, no prioritization | One form, enforce ruthlessly |
| No WIP limits | Context switching, slipped quality | Limit columns; physically block pulls |
| System team as "extra duty" | Drift, unhappy contributors | Dedicated owner + roadmap |
| Skipping post-launch measure | No feedback loop, repeats mistakes | +30-day metric review built into ticket |
| Sync-only rituals | Excludes time zones; meeting fatigue | Async standup default |
| Decline-with-no-reason | Erodes trust with PMs / squads | Template requires reason + alternative |

## Output Format

- Linear project board with template + WIP columns
- Notion handbook (Diátaxis): how-tos, reference, explanations, tutorials
- Quarterly metrics dashboard (throughput, lead time, system adoption, outcomes)
- Capacity sheet refreshed weekly
- Public design roadmap shared with PM + eng leadership

## Authoritative References

- https://www.designopsassembly.com/resources
- https://diataxis.fr/
- https://linear.app/docs
- https://www.invisionapp.com/inside-design/design-ops-handbook/
- https://www.nngroup.com/articles/design-ops-101/

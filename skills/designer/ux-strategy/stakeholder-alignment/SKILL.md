---
name: stakeholder-alignment
description: Build a stakeholder map (power/interest), RACI, communication cadence, alignment workshop, and decision log (design ADR) so design decisions ship with explicit, durable consent.
---
# Stakeholder Alignment
Alignment is not consensus. It is *informed consent on who decides what, by when, with what evidence* — and a written record when minds change.

## When to Use
- Project kickoff or re-scoping.
- Cross-team or cross-org initiatives with diffuse ownership.
- Recurring re-litigation of past decisions.
- New executive sponsor or reorg.
- Pre-launch sign-off and go/no-go.
- Post-mortem revealing alignment debt.

## Stack Baseline (2026)
| Layer | Tool / Framework |
|---|---|
| Stakeholder map | Mendelow Power/Interest grid |
| Roles | RACI (or DACI / RAPID variants) |
| Decision style | Bezos Type-1/Type-2, Cynefin (clear/complicated/complex/chaotic) |
| Workshop | Atlassian Team Playbook (Roles & Responsibilities, Project Poster) |
| Decisions of record | Design ADR (architecture decision record adapted) |
| Comms | Notion / Coda hub, Loom async, weekly written update |
| Cadence | Working group, steering, demo, sign-off gates |

## Prerequisites
- Named single accountable sponsor.
- A written design brief (problem, audience, success, non-goals).
- List of all parties touched by the work (legal, support, sales, partners, ops).
- Authority to publish a decision log and have it respected.

## Instructions
1. **Inventory stakeholders.** Cast wide. For each: name, role, team, what they need from this work, what they fear, decision rights they hold.
2. **Plot Power × Interest grid.** Four quadrants → strategy:
   - *Manage closely* (high/high) — co-create, weekly 1:1s.
   - *Keep satisfied* (high/low) — concise exec updates, no surprises.
   - *Keep informed* (low/high) — newsletter, demos, channel.
   - *Monitor* (low/low) — quarterly digest.
3. **Build the RACI** at the *decision* level, not the task level. Rows = key decisions (problem framing, success metric, scope cut, launch gate, post-launch criteria). One *A* per row, max two *R*s, *C*s named individually, *I*s by group.
4. **Classify each decision** as Type-1 (irreversible, slow & inclusive) or Type-2 (reversible, fast & delegated). Most design decisions are Type-2 — protect that.
5. **Run an alignment workshop** (90 min):
   - Read brief silently (10).
   - Risks & assumptions sticky-storm (15).
   - Walk RACI row by row, capture dissent (30).
   - Confirm communication cadence and escalation path (15).
   - Sponsor signs (5). Decisions logged (15).
6. **Define cadence.** Working group weekly, steering bi-weekly, demo every two sprints, sign-off gates pre-discovery / pre-build / pre-launch.
7. **Open a decision log (Design ADR).** One entry per decision: context, options considered, decision, consequences, decider, date, review trigger. Public, append-only.
8. **Write async-first updates.** Weekly written update: progress, decisions made, decisions needed, risks, asks. Beats most meetings.
9. **Re-baseline** at scope change >20%, sponsor change, or missed gate.

### Design ADR Template
```
ADR-NN: <decision title>
Date · Decider · Status (proposed / accepted / superseded)
Context: <why now, evidence>
Options: <A / B / C with trade-offs>
Decision: <chosen option>
Consequences: <what we accept, what we lose>
Review trigger: <date or condition>
```

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Committee accountability | Nothing decides | One *A* per decision, named |
| RACI on tasks not decisions | Becomes project-management noise | Rows = decisions, not deliverables |
| All decisions treated as Type-1 | Paralysis and over-meeting | Tag Type-2; delegate and move |
| No decision log | Same debate repeats | Append-only ADR log, public |
| Meeting-first comms | Excludes async stakeholders | Written weekly update first; meetings only on dissent |
| Stakeholders surface late | Eleventh-hour vetoes | Inventory in week 1; legal/security/support invited early |

## Output Format
- `stakeholder-map.png` — Power/Interest grid.
- `raci.md` — decision-level matrix.
- `cadence.md` — meetings, channels, sign-off gates.
- `adr/` — append-only decision log, one file per ADR.
- Weekly written update template in repo.

## Authoritative References
- Mendelow — Power/Interest stakeholder analysis: https://www.mindtools.com/aol0rms/stakeholder-analysis
- Atlassian Team Playbook — Roles & Responsibilities, DACI: https://www.atlassian.com/team-playbook
- Jeff Bezos — Type-1 / Type-2 decisions (2015 letter): https://www.aboutamazon.com/news/company-news/2016-letter-to-shareholders
- Michael Nygard — Architecture Decision Records: https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions
- Dave Snowden — Cynefin framework: https://thecynefin.co/about-us/about-cynefin-framework/
- John Doerr — Measure What Matters (OKR cascades): https://www.whatmatters.com/

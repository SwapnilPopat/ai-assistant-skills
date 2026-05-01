---
name: design-review-process
description: Define an async-first design review cadence with kickoff, midpoint, and final gates, RACI ownership, ADRs for major decisions, and SLAs that keep teams shipping.
---

# Design Review Process

A lightweight, gated review process that protects quality without becoming a bottleneck.

## When to Use

- Multiple squads ship in parallel and need consistent quality bars
- Reviews are blocking velocity or, conversely, never happen
- Major decisions are being relitigated because rationale is unrecorded
- Cross-discipline alignment (design, eng, PM, research, legal, brand) is required
- Distributed team needs an async-first default with rare sync sessions
- Leadership asks for visibility into design quality

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Review surface | Figma + Dev Mode, Loom walkthroughs |
| Decision record | ADRs in repo (`docs/adr/NNNN-*.md`) |
| Async discussion | Slack thread + Figma comments |
| Sync (when needed) | 30-min Zoom, recorded |
| Tracking | Linear "Design Review" workflow states |
| Governance | RACI matrix per stage, DesignOps Assembly templates |
| Knowledge base | Notion using Diátaxis structure |

## Prerequisites

- Defined RACI per review stage (see step 3)
- Reviewer SLA published (e.g., async response in 1 business day)
- ADR template adopted; numbering convention agreed
- Linear states: `Ready for Review` → `Changes Requested` → `Approved`
- Office-hours slot weekly for blocked threads

## Instructions

1. **Three gates, not four.** Compress to *Kickoff*, *Midpoint*, *Final*. Skipping a gate requires written justification in the ticket.
2. **Per-gate intent and reviewers:**
   - **Kickoff** — problem framing + success metrics. Reviewers: design lead, PM, research, tech lead.
   - **Midpoint** — direction selected, key flows at mid-fi. Reviewers: design lead, eng owner, content, accessibility specialist.
   - **Final** — production-ready, all states, handoff complete. Reviewers: eng owner, QA, brand (if external-facing), legal/privacy (if data).
3. **RACI matrix (publish in Notion):**

   | Activity | Designer | Design Lead | PM | Eng Owner | Research |
   | --- | --- | --- | --- | --- | --- |
   | Frame brief | R | A | C | I | C |
   | Kickoff review | R | A | C | C | C |
   | Midpoint review | R | A | I | R | I |
   | Final review | R | A | I | A | I |
   | ADR authored | R | A | C | C | I |

4. **Async-first protocol.** Designer posts a Loom (≤5 min) + Figma link + 3 specific asks. Reviewers respond in-thread within SLA. Sync meeting only if ≥2 reviewers request it OR a decision is reversed.
5. **ADR for any decision that:** changes a public surface, sets a precedent, overrides the design system, or carries privacy / a11y / brand risk. Template: `Status / Context / Decision / Alternatives / Consequences / Links`.
6. **SLA matrix:**

   | Stage | Async response | Approval window |
   | --- | --- | --- |
   | Kickoff | 1 business day | 3 days |
   | Midpoint | 1 business day | 3 days |
   | Final | Same day | 1 day |

7. **Measure the process.** Track lead time per gate, % decisions with ADRs, reopen rate. Review quarterly in DesignOps retro.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Sync-only reviews | Excludes time zones, no record | Loom + thread default; sync as escalation |
| No RACI | Approval ambiguity, repeated reviews | Publish + link in every ticket |
| Decisions without ADRs | Re-debated months later | Block "Approved" state until ADR linked |
| Open-ended SLA | Reviews become permanent backlog | Auto-escalate to lead after SLA breach |
| One reviewer for everything | Burnout, single point of failure | Rotating duty roster per squad |
| Gate inflation (5+ gates) | Process tax > quality benefit | Hard cap at 3 gates |

## Output Format

- `docs/design-review.md` — process, RACI, SLA, gate criteria
- `docs/adr/` — numbered ADRs, Conventional Commits when changed
- Linear template with required fields (asks, Loom, Figma, brief)
- Quarterly metrics dashboard (lead time, reopen rate, ADR coverage)

## Authoritative References

- https://adr.github.io/
- https://github.com/joelparkerhenderson/architecture-decision-record
- https://www.designopsassembly.com/resources
- https://www.nngroup.com/articles/design-reviews/
- https://help.figma.com/hc/en-us/articles/360039823654-Use-comments

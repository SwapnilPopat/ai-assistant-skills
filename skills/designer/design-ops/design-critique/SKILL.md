---
name: design-critique
description: Facilitate structured, psychologically-safe design critiques that separate intent from execution and produce owned, time-bound action items.
---

# Design Critique

A facilitation skill for turning design feedback from opinion-trading into evidence-based, decision-driving conversation.

## When to Use

- Mid-fidelity work needs directional feedback before investing in polish
- Multiple solution sketches must be narrowed to a testable direction
- Cross-functional reviewers (PM, eng, research, content) need a shared protocol
- A team is drifting into HiPPO-driven or aesthetic-only feedback
- Onboarding new designers who need a repeatable feedback ritual
- Async critique is needed across time zones (Loom + FigJam)

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Canvas + comments | Figma (Variables, Dev Mode), FigJam |
| Async walkthrough | Loom (≤5 min), Figma comment threads |
| Whiteboard alternative | Miro |
| Decision capture | Linear issue or ADR in Notion / repo |
| Comms | Slack thread per critique, pinned summary |
| Cadence ownership | DesignOps Assembly playbooks, RACI |
| Research linkage | ResearchOps repo (Dovetail / Notion) |

## Prerequisites

- Designer has written a one-page brief (goal, audience, constraints, asks)
- Work is at the right fidelity for the question being asked
- Reviewers invited by role, not seniority; max 5–7 active voices
- Facilitator distinct from presenter; timekeeper assigned
- Norms posted: critique the work, not the person; observation before opinion

## Instructions

1. **Frame with a structured prompt.** Presenter posts 24h ahead:
   - **Goal:** what user / business outcome
   - **Audience:** who it serves, key constraints
   - **Stage:** explore / refine / polish
   - **Asks:** 2–3 specific questions (e.g., "Does the empty state earn the upsell?")
   - **Out of scope:** what NOT to critique
2. **Run a 45-min time-boxed agenda:**
   - 00–05 Context (presenter, no defending)
   - 05–10 Silent review + sticky notes in FigJam
   - 10–25 Intent round — does the design serve the stated goal?
   - 25–40 Execution round — craft, system fit, accessibility, edge cases
   - 40–45 Synthesis — owner reads back top 3 actions
3. **Use disciplined feedback stems:** *I notice… / I wonder… / What if… / I think… because…* Reviewers tag each comment `intent` or `execution`.
4. **Capture decisions, not discussion.** Facilitator writes a Linear issue per action: owner, due date, definition of done. Major direction changes get an ADR.
5. **Close the loop.** Presenter posts a Loom or thread within 1 sprint showing what changed and why some feedback was *not* taken.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Critique without a brief | Reviewers invent their own goals | Require the 4-field prompt or postpone |
| Mixing intent and execution | Polish notes drown out strategic gaps | Two explicit rounds, tag every comment |
| Silent seniors, loud juniors (or vice versa) | Loses signal, kills safety | Silent-review first, round-robin speaking |
| "Designing by committee" merge of all suggestions | Incoherent result | Presenter is the decider; rationale required |
| No follow-up | Critique becomes performative | Loom recap + Linear actions are non-negotiable |
| Polishing prototypes in explore stage | Wastes capacity, anchors thinking | Match fidelity to the ask |

## Output Format

- One-page brief (pre-read)
- FigJam board with tagged sticky notes archived
- Decision log: 3–5 action items in Linear with owners + dates
- Optional ADR for direction-level changes
- Async recap (Loom ≤5 min or Slack thread) within 24h

## Authoritative References

- https://www.nngroup.com/articles/design-critiques/
- https://www.designcritiqueguide.com/
- https://help.figma.com/hc/en-us/articles/360039823654-Use-comments
- https://www.designopsassembly.com/resources
- https://www.intercom.com/blog/giving-better-design-feedback/

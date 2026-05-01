---
name: usability-test-plan
description: Plan a moderated or unmoderated usability test with realistic tasks, think-aloud protocol, SUS/SEQ/UMUX-Lite metrics, accessibility participants, and a pilot. Use to evaluate prototypes or live products against measurable criteria.
source: NN/g, Steve Krug, ISO 9241-11
---

# Usability Test Plan

Design a defensible usability study that yields decisions, not just observations.

## When to Use
- Validating a prototype, redesign, or new flow against measurable criteria.
- Diagnosing drop-off in a known funnel before re-designing.
- Benchmarking with SUS over time or against a competitor.
- **When NOT to use**: discovery (use interviews), preference (use surveys), IA (use tree testing), aesthetic-only (use first-click or 5-second tests).

## Stack Baseline (2026)
| Need | Tool / Standard |
|---|---|
| Moderated remote | Lookback, UserTesting, Userlytics |
| Unmoderated | Maze, Lyssna, UserTesting |
| Recruit (incl. assistive-tech users) | Ethnio, Fable, Access Works, UserInterviews |
| Metrics | SUS, SEQ, UMUX-Lite, task success/time/errors |
| Repository | Dovetail, Condens |
| Methods + standards | NN/g usability testing articles, ISO 9241-11 (effectiveness/efficiency/satisfaction), ISO 9241-210 (HCD process) |
| Compliance | GDPR consent for screen + face recording; explicit retention period |

## Prerequisites
- Stable prototype or build (no dead links in tested flows; pilot proves this).
- 3-5 research questions and a hypothesis per question.
- Recruiting plan including ≥1 participant per relevant assistive technology if accessibility is in scope.

## Instructions
1. **State research questions** and the decision each will inform. No decision → no question.
2. **Pick method**:
   - **Moderated** for diagnostic depth (n=5-8 per segment per Nielsen's saturation).
   - **Unmoderated** for benchmarking and scale (n=20-50 for stable rates).
3. **Recruit**: screener for behavior, not just demographics; include assistive-tech users where applicable; oversample 20%.
4. **Write tasks**: realistic scenario + outcome, no UI vocabulary. *"You need to refund the last order from Acme — do that now."* Not *"Click the Refund button."* 4-6 tasks per session for 60-min slot.
5. **Define success criteria per task**: completion (binary), time-on-task target, max errors, plus SEQ rating right after each task.
6. **Choose post-session metrics**:
   - **SUS** (10 items, score 0-100; ≥68 = above average; ≥80 = excellent).
   - **UMUX-Lite** (2 items, fast benchmark).
   - **SEQ** per task (1-7 scale, single-item ease).
7. **Think-aloud protocol**: concurrent for diagnosis, retrospective for sensitive/clinical tasks.
8. **Facilitator script**: intro + consent + warm-up + tasks + post-task probes + SUS + debrief. Neutral phrasing only; no leading reactions.
9. **Pilot with 1-2 participants**: data discarded; fix script, prototype, and timing before main run.
10. **Analysis plan**: severity rate issues (Nielsen 0-4), triangulate qual + quant; readout = top 5 issues with evidence + fix recommendation.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Tasks that name the UI | Cues the answer | Frame as outcome the user wants |
| Skipping pilot | Bad task wording wastes 5 sessions | Always pilot |
| No accessibility participants | Ships exclusion | Recruit AT users when in scope |
| Reporting averages on n=5 | Statistical theater | Report rates with CIs only at n≥20 |
| SUS as the only metric | Misses task-level pain | Pair with SEQ per task |
| Moderator nodding/agreeing | Biases think-aloud | Train neutral acknowledgments |
| No severity rating | Every issue looks equal | Apply Nielsen 0-4 severity |

## Output Format
- Plan doc: questions, hypotheses, method, sample, tasks, metrics, schedule, consent, analysis.
- Facilitator script + observer note template.
- Pilot checklist.
- Readout template: top 5 issues, severity, evidence clip, recommended fix, owner.

## Authoritative References
- https://www.nngroup.com/articles/usability-testing-101/
- https://www.nngroup.com/articles/how-many-test-users/
- https://measuringu.com/sus/
- https://www.iso.org/standard/63500.html
- https://www.iso.org/standard/77520.html
- https://www.w3.org/WAI/test-evaluate/

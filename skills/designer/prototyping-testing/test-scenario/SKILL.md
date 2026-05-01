---
name: test-scenario
description: Write usability test scenarios that elicit realistic behavior using context-rich, non-leading tasks with explicit success criteria and Given-When-Then framing.
---
# Test Scenario
Scenarios are the script that decides whether you measure real behavior or watch users decode UI labels.

## When to Use
- Moderated or unmoderated usability sessions.
- Pre-release validation of critical journeys.
- Comparative testing between designs or against competitors.
- Onboarding research for a new role/persona.
- Building a regression test set for a regularly tested flow.

## Stack Baseline (2026)
- **Moderated:** UserTesting, dscout, Lookback, User Interviews, Zoom + Otter.
- **Unmoderated:** Maze, Lyssna, Useberry, UserTesting Flash.
- **Stimuli:** Figma prototype with Variables for state, or staging build behind feature flag.
- **Note capture:** Dovetail, Reduct, EnjoyHQ; AI transcription + tagging (with consent).
- **Companion methods:** Optimal Workshop tree tests for IA-only questions.

## Prerequisites
- Research goal and decisions the results will inform.
- Persona and screener defined.
- Working prototype/build with stable data and edge states.
- Pilot slot booked before main sessions.

## Instructions
1. **Anchor on a user goal**, not a UI action. The scenario should be true outside the product.
2. **Use the scenario template:**
   - **Context:** "You just moved to Berlin and your bank app is in German. It's payday."
   - **Trigger:** "You notice the rent transfer didn't go through."
   - **Goal:** "Find out why and fix it before tonight."
   - **Constraint (optional):** "You only have your phone."
   - **Success criteria (hidden from participant):** transaction details opened, retry initiated, confirmation seen, ≤3 minutes, ≤2 unaided assists.
3. **Add Given-When-Then for the moderator/observer:**
   - *Given* the user is signed in on mobile with a failed transfer in the last 7 days
   - *When* they attempt to diagnose and retry
   - *Then* they reach the retry confirmation without help
4. **Write 4–7 scenarios per session** covering: critical happy path, common edge case, error recovery, discovery (open-ended), and one accessibility-relevant task. Total session ≤60 min moderated / ≤20 min unaided.
5. **Strip leading clues.** Avoid UI verbs ("tap *Manage*"), feature names, and order hints. Use the user's vocabulary from prior interviews.
6. **Define metrics per scenario:**
   - Effectiveness: completion (binary), errors, assists.
   - Efficiency: time-on-task (median), clicks/taps.
   - Satisfaction: post-task SEQ (1–7) and confidence (1–5); SUS at session end.
7. **Counter-balance order** across participants to control learning effects.
8. **Pilot with 2** participants; revise wording where they ask for clarification — that's a leak.
9. **Run sessions** with a single observer note-taker per session; record with consent.
10. **Synthesize:** per-scenario completion %, top frictions tagged to UI elements, severity, and recommended fix. Use saturation (typically 5–8 per persona for qualitative) to decide when to stop.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Task mirrors the UI label | Measures reading, not behavior | Use user-goal language only |
| No success criteria | Pass/fail becomes opinion | Pre-define observable criteria |
| Too many tasks | Fatigue inflates errors late in session | Cap at 4–7; budget time |
| Asking "Was that easy?" mid-task | Leads the participant | Use SEQ post-task only |
| Scenarios assume product knowledge | Excludes real first-time users | Include onboarding context |
| Ignoring edge/error paths | Ship breaks under real conditions | Always include 1 error-recovery task |
| No pilot | Ambiguous wording wastes a recruit | Always pilot with 1–2 |

## Output Format
Scenario set: research goal, persona, prototype link, ordered scenarios (context, trigger, goal, success criteria, GWT, metrics), moderator script, consent form, and a results template per scenario.

## Authoritative References
- https://www.nngroup.com/articles/task-scenarios-usability-testing/
- https://www.nngroup.com/articles/single-ease-question/
- https://www.usability.gov/how-to-and-tools/methods/scenarios.html
- https://measuringu.com/sus/
- https://www.nngroup.com/articles/how-many-test-users/

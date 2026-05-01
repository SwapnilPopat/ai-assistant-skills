---
name: click-test-plan
description: Plan unmoderated first-click and 5-second tests that quantify findability, comprehension, and time-on-task with statistically useful sample sizes.
---
# Click Test Plan
Lightweight, high-volume tests that answer "Can people find it?" and "What did they take away?" before investing in moderated research.

## When to Use
- Validating navigation IA, hero comprehension, or CTA placement.
- Choosing between 2–3 layout variants quickly.
- Smoke-testing a redesign before moderated sessions.
- Measuring whether a label or icon is self-evident.
- Pre-launch check that critical actions are reachable in one click.

## Stack Baseline (2026)
- **Unmoderated platforms:** Maze, Lyssna (formerly UsabilityHub), Useberry, UserTesting Flash.
- **Stimuli source:** Figma prototype frames or static PNG/SVG exports; Dev Mode for dimensions.
- **IA companion tests:** Optimal Workshop (Treejack, OptimalSort) for tree/card sorts.
- **Recruitment:** platform panels, Respondent.io, User Interviews; internal panel for niche segments.
- **Analytics overlay:** heatmap + first-click map exported from the platform.

## Prerequisites
- Clear research question per screen ("Where would you click to update payment?").
- One stable stimulus per variant (no half-built prototypes).
- Defined target persona and screener questions.
- Success criteria agreed before running.

## Instructions
1. **Pick the test type per question:**
   - **First-click test** — findability of a single action on a single screen.
   - **5-second test** — recall of purpose, hierarchy, brand after brief exposure.
   - **Click test (multi-step)** — short task across 2–4 screens; measures path, not full flow.
2. **Write the task list.** One task per screen, scenario-led, no leading verbs from the UI label:
   - Bad: "Click *Manage subscription*."
   - Good: "You want to cancel before the next charge. Where would you click first?"
3. **Define success per task:** correct target region (hit-zone), max time (e.g., ≤10s for first-click), and a confidence rating (1–5).
4. **Sample size:** n=30+ per variant for stable first-click percentages (±10pp at 95% CI); n=50+ if comparing variants statistically; n=5–10 only acceptable for directional pilots.
5. **Add qualitative follow-ups:** 1–2 open questions per task ("What did you expect to happen?", "What was unclear?"). Keep total survey ≤7 minutes.
6. **Screen and randomize.** Screener for persona; randomize variant assignment and task order to control fatigue/order effects.
7. **Pilot with 3–5 internal users** to catch ambiguous tasks before spending panel credits.
8. **Launch and monitor** drop-off. If completion <70%, the test is likely broken — pause.
9. **Analyze:**
   - First-click success rate + 95% CI.
   - Time-to-first-click (median, not mean).
   - Heatmap of misclicks → IA hypotheses.
   - Recall themes from 5-second tests (tag and count).
10. **Report** with hit-zone overlays, top 3 misclick destinations, qualitative themes, and a Ship/Iterate/Redesign recommendation.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Tiny samples (n=5) treated as quantitative | Confidence intervals are ±40pp | Use n≥30 for any % claim |
| Leading task wording mirrors UI label | Inflates success artificially | Use user-goal language, not UI verbs |
| Testing a half-broken prototype | Drop-off masks real findability | Stabilize stimulus; pilot internally |
| Mean time reported | Skewed by outliers | Report median + IQR |
| One screen tested in isolation | Misses upstream context | Add a 1-line scenario or prior screen |
| No qualitative follow-up | "Why" stays a mystery | Always pair clicks with 1–2 open Qs |
| Comparing variants without randomization | Order effects confound results | Randomize assignment and task order |

## Output Format
A 1–2 page plan: research questions, stimuli list with links, task wording, success criteria, sample size + power note, screener, timeline, and a results template (hit-zone images + metrics table + themes + recommendation).

## Authoritative References
- https://help.lyssna.com/en/articles/4434925-first-click-tests
- https://help.maze.co/hc/en-us/categories/360003045953-Test-types
- https://www.nngroup.com/articles/first-click-testing/
- https://www.nngroup.com/articles/the-5-second-test/
- https://www.optimalworkshop.com/learn/101s/tree-testing/

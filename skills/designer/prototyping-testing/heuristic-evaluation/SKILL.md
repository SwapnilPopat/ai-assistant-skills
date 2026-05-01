---
name: heuristic-evaluation
description: Run a structured Nielsen heuristic evaluation with 3–5 evaluators, severity ratings 0–4, and aggregated findings as a fast complement to user testing.
---
# Heuristic Evaluation
A discount-usability method that surfaces 60–80% of problems before recruiting users — never as a replacement for them.

## When to Use
- Early-stage design needs a sanity check before moderated testing.
- Competitive audit of a rival product.
- Triage of a legacy flow with unknown debt.
- Sprint review where user research is not yet feasible.
- Pre-launch quality gate for a redesigned area.
- Onboarding new designers to an existing surface.

## Stack Baseline (2026)
- **Heuristics:** Nielsen's 10 (1994, restated 2024); domain sets (Shneiderman's 8 Golden Rules; mobile heuristics; data-viz; gen-AI heuristics from NN/g 2023–2025).
- **Capture:** FigJam or Miro board with one sticky per finding; Figma frames as evidence.
- **Tracking:** Linear/Jira with severity field; Notion/Confluence for the report.
- **Companion checks:** axe DevTools for accessibility overlap; Stark for contrast.

## Prerequisites
- Defined scope (screens, flows, personas, device).
- 3–5 evaluators, ideally with mixed seniority and at least one domain expert.
- Agreed heuristic set and severity rubric distributed beforehand.
- Working build or stable prototype with realistic content.

## Instructions
1. **Frame the scope.** Personas, top tasks, devices, locales. Out-of-scope items listed explicitly.
2. **Brief evaluators** on the heuristic set and the severity scale:
   | Score | Label | Meaning |
   |---|---|---|
   | 0 | Not a problem | Disagreement or false positive |
   | 1 | Cosmetic | Fix if time permits |
   | 2 | Minor | Low priority, fix next cycle |
   | 3 | Major | High priority, fix before release |
   | 4 | Catastrophe | Blocker — must fix before shipping |
3. **Pass 1 — solo walkthrough.** Each evaluator independently traverses key tasks, logging findings with: screenshot, location, heuristic violated, severity, suggested fix.
4. **Pass 2 — solo deep dive.** Re-walk to inspect components, edge states, errors, and accessibility hooks.
5. **Aggregate.** Merge duplicate findings; recompute severity as the median across evaluators (not mean — resists outliers). Flag findings raised by ≥2 evaluators as high-confidence.
6. **Cluster by heuristic** to reveal systemic patterns (e.g., 7 of 30 issues are "Visibility of system status" → loading/empty-state debt).
7. **Prioritize** by severity × reach × fix cost. Separate quick wins (sev 3–4, low cost) from systemic refactors.
8. **Report:** executive summary, scope, top 10 issues with evidence, full findings table, heuristic heatmap, and a backlog-ready issue list.
9. **Hand off** to engineering with linked tickets; schedule re-evaluation after fixes.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Single evaluator | Catches only ~35% of issues | Use 3–5 evaluators (NN/g curve) |
| Treating it as a substitute for user testing | Misses behavioral surprises | Always pair with moderated testing |
| Mean severity | One harsh rater skews priority | Use median across evaluators |
| No evidence attached | Fixes get debated forever | Screenshot + selector for every finding |
| Vague heuristic mapping | Hard to spot systemic issues | Tag every finding with one primary heuristic |
| Mixing accessibility opinions with WCAG facts | A11y bugs deprioritized | Cross-link to WCAG SC; treat as compliance |
| No re-evaluation after fix | Regressions return | Re-run on changed scope each release |

## Output Format
Findings table (ID, screen, heuristic, severity, description, evidence, suggested fix, owner) + heuristic heatmap + top-10 narrative + backlog of linked tickets.

## Authoritative References
- https://www.nngroup.com/articles/ten-usability-heuristics/
- https://www.nngroup.com/articles/how-to-conduct-a-heuristic-evaluation/
- https://www.nngroup.com/articles/how-many-evaluators-for-heuristic-evaluation/
- https://www.cs.umd.edu/users/ben/goldenrules.html
- https://www.nngroup.com/articles/severity-ratings/

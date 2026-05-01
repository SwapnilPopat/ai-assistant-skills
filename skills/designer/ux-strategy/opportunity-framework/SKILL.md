---
name: opportunity-framework
description: Use Teresa Torres' Opportunity Solution Tree to branch from a desired outcome to evidenced unmet needs, then to testable solutions and assumption tests — never solutions disguised as opportunities.
---
# Opportunity Framework
Opportunities are *unmet customer needs, pains, and desires* — never features. The OST keeps discovery honest by forcing the chain Outcome → Opportunity → Solution → Assumption Test.

## When to Use
- Continuous discovery cadence (weekly research → weekly tree update).
- Quarterly planning when picking which problems to fund.
- A backlog full of solutions with no problem statement.
- Multiple stakeholders pushing pet features.
- Mapping a research corpus into a prioritized portfolio.
- Choosing between competing roadmap candidates.

## Stack Baseline (2026)
| Layer | Tool / Framework |
|---|---|
| Tree | Teresa Torres — Opportunity Solution Tree |
| Outcome | Tied to North Star L1 input or company OKR |
| Need framing | JTBD job steps, Kano (must / perf / delight) |
| Sizing | RICE, ICE, Cost of Delay |
| Prioritization | Weighted scoring on outcome impact + evidence strength |
| Assumption testing | David Bland — Testing Business Ideas (assumption map → smallest test) |
| Workspace | Miro / FigJam OST template |
| Evidence | Dovetail / Notably / EnjoyHQ research repo |

## Prerequisites
- A defined product outcome (single metric movement, e.g., "increase weekly activation by 10%").
- Research practice generating ≥1 customer touch per week.
- A research repo where opportunities can cite verbatim evidence.
- Cross-functional trio (Product, Design, Engineering) co-owning the tree.

## Instructions
1. **Anchor the tree on one product outcome.** Not company-level; specific enough that a trio can move it in a quarter. Wrong: "grow revenue." Right: "lift week-1 activation from 32% → 42%."
2. **Branch into opportunities.** Each opportunity = an *unmet need, pain, or desire* expressed in customer language, sourced from research evidence (quote, observation, behavior). Use JTBD job steps as scaffolding.
3. **Test the opportunity definition.** Reject any node that is a solution ("add SSO"), a feature ("dark mode"), or a metric ("reduce churn"). Ask: "What is the customer trying to do, and what is in their way?"
4. **Decompose** large opportunities into child opportunities until each is small enough that a single solution could plausibly address it.
5. **Score & select** opportunities by expected impact on the outcome × evidence strength × strategic fit. Pick 1-3 to pursue this cycle. Mark the rest as parked, not killed.
6. **Branch each chosen opportunity into 3+ solutions.** Forcing multiple solutions prevents premature commitment.
7. **For each solution, list assumptions** (desirability, viability, feasibility, usability, ethics). Map by *importance × evidence*. The riskiest unknown is your next test.
8. **Design the smallest test** (interview, prototype, fake door, A/B, concierge). Define pass/fail and kill criteria *before* running.
9. **Update the tree weekly.** Trees are living artifacts; old branches get archived, new evidence rewrites the map.
10. **Decision log.** Every prune or pivot is logged with date, evidence, and decider.

### Tree Skeleton
```
Outcome: <metric, target, horizon>
├─ Opportunity 1 (need / pain / desire) — evidence: <quotes>
│   ├─ Solution A → Assumptions → Test
│   ├─ Solution B → ...
├─ Opportunity 2 ...
└─ Parked opportunities ...
```

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Solutions disguised as opportunities | Skips the why; locks in answers | Rewrite as customer need with evidence |
| One solution per opportunity | Anchors team prematurely | Require ≥3 solution branches |
| Tree built once, abandoned | Ceases to reflect reality | Weekly trio update as part of discovery |
| No assumption tests | Ships untested bets | Each solution → riskiest assumption → smallest test |
| Outcome too broad | Cannot move it in a quarter | Constrain to one team-influenceable metric |
| Opportunity scoring without evidence | Becomes opinion poll | Require evidence link per opportunity |

## Output Format
- Live OST in Miro / FigJam, owner named, last-updated date.
- `discovery-log.md`: weekly entries — touches, opportunities added, tests run, decisions.
- Each test: brief, method, criteria, result, decision (persevere / pivot / kill).
- Quarterly review summarizing branches pursued, dropped, parked.

## Authoritative References
- Teresa Torres — *Continuous Discovery Habits* / OST: https://www.producttalk.org/opportunity-solution-tree/
- David Bland — *Testing Business Ideas* (assumption mapping): https://www.testingbusinessideas.com/
- Marty Cagan — *Inspired* / *Empowered*: https://www.svpg.com/
- Strategyzer — Value Proposition Canvas: https://www.strategyzer.com/library/the-value-proposition-canvas
- Intercom — JTBD interview guide: https://www.intercom.com/books/jobs-to-be-done
- Reforge — Opportunity Sizing: https://www.reforge.com/

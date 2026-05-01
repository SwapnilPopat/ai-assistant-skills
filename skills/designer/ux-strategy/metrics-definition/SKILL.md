---
name: metrics-definition
description: Define a metric tree (North Star → L1 inputs → L2 leading) using HEART and Goal-Signal-Metric, with explicit guardrails so design impact is measurable, not vanity.
---
# Metrics Definition
Good metrics force decisions. Bad metrics make decks. Build a tree that connects design moves to customer value and revenue.

## When to Use
- Setting up measurement for a new product, feature, or redesign.
- Auditing an existing dashboard full of vanity counts.
- Tying design OKRs to company OKRs.
- Pre-launch instrumentation review.
- Choosing the success criterion in a design brief or experiment plan.
- Negotiating with PM/eng about what "done" means.

## Stack Baseline (2026)
| Layer | Tool / Framework |
|---|---|
| North Star | Amplitude North Star Playbook |
| UX dimensions | Google HEART (Happiness, Engagement, Adoption, Retention, Task success) |
| Funnel | AARRR (Acquisition, Activation, Retention, Referral, Revenue) |
| Translation | Google Goal-Signal-Metric |
| Goal-setting | OKRs (Doerr) |
| Instrumentation | Amplitude, Mixpanel, PostHog, Snowflake + dbt |
| Reporting | Tableau, Looker, Mode |
| Guardrails | A/B platforms (Statsig, Eppo, GrowthBook) |

## Prerequisites
- A North Star Metric (or commitment to define one — see north-star-vision skill).
- Event taxonomy or willingness to author one (`object_action`).
- Analytics engineer / data partner identified.
- Agreement on segment cuts (new vs returning, plan tier, geo, platform).

## Instructions
1. **Anchor on the North Star.** Single metric that (a) reflects customer value delivered, (b) is a leading indicator of revenue, (c) is measurable at session/event level. Reject revenue or DAU as NSM in most cases.
2. **Decompose into the metric tree.**
   - *L1 inputs*: 3-5 factors that mathematically or causally drive NSM (breadth × depth × frequency × efficiency).
   - *L2 leading*: signals teams influence weekly (activation rate, time-to-value, error rate).
3. **Apply HEART per surface** — fill a row for each: Happiness, Engagement, Adoption, Retention, Task success. Not every cell needs a metric; mark N/A explicitly.
4. **Translate via Goal-Signal-Metric.** For each goal, name the user signal, then the metric, target, and reporting cadence.
5. **Add guardrails.** For every primary metric, at least one counter-metric (latency, error rate, support tickets, accessibility violations, unsubscribe rate). Ship cannot raise primary while breaking guardrail.
6. **Distinguish vanity vs actionable.** Vanity = always-up, no decision attached. Actionable = ties to a lever a team can pull within a quarter.
7. **Author the event spec.** Naming convention, properties, PII rules, sampling, ownership. Review with data engineering.
8. **Document in a metrics catalog** (one row per metric: definition, SQL/source, owner, freshness, target, guardrail, last-validated date).
9. **Review quarterly.** Retire stale metrics; tighten definitions; re-baseline targets.

### Metric Tree Skeleton
```
NSM: <single sentence, units, cadence>
├─ L1 input A  (breadth)
│   ├─ L2 leading: ...
├─ L1 input B  (depth)
├─ L1 input C  (frequency)
└─ L1 input D  (efficiency)
Guardrails: latency, error rate, a11y, support volume
```

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Vanity metrics (DAU, pageviews) | Always green; no decision | Require a lever and a guardrail per metric |
| NSM = revenue | Lags too long; ignores value | Pick a leading proxy of value delivered |
| No guardrails | Local wins, global losses | Mandatory counter-metric per primary |
| Metric sprawl (40+ KPIs) | Nothing is a priority | Cap dashboard at NSM + 5 L1 + guardrails |
| Definitions drift | Numbers stop matching | Single catalog; SQL owned by data eng |
| HEART filled mechanically | Adds noise | Allow N/A; justify each populated cell |

## Output Format
- `metrics.md` with NSM statement, metric tree diagram, HEART table, guardrails.
- `metrics-catalog.csv` (name, definition, source, owner, target, guardrail, last validated).
- Tracking plan / event spec in repo, reviewed by data eng.
- Quarterly review note appended.

## Authoritative References
- Amplitude — North Star Playbook: https://amplitude.com/books/north-star
- Google — HEART framework (Rodden et al.): https://research.google/pubs/pub36299/
- John Doerr — Measure What Matters (OKRs): https://www.whatmatters.com/
- Dave McClure — AARRR Pirate Metrics: https://www.500hats.com/
- Ron Kohavi — *Trustworthy Online Controlled Experiments* (guardrails): https://experimentguide.com/

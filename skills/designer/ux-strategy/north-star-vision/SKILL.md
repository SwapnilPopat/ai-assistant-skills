---
name: north-star-vision
description: Define a North Star Metric and vision narrative using the Amplitude framework — a single measurable proxy of customer value that leads revenue and decomposes into team-influenceable inputs.
---
# North Star Vision
A North Star is not a slogan. It is one sentence, one metric, and a tree of inputs that lets every team see how their work compounds into customer value.

## When to Use
- New product, business unit, or strategic reset.
- Teams optimize local metrics that conflict with each other.
- Leadership cannot answer "what does good look like in 2 years?" in one line.
- Roadmaps swing on opinion rather than evidence.
- Funding round, board narrative, or annual planning.
- Post-acquisition or org restructure.

## Stack Baseline (2026)
| Layer | Tool / Framework |
|---|---|
| NSM authoring | Amplitude North Star Playbook |
| Customer value | JTBD, Strategyzer Value Proposition Canvas |
| Strategy context | Wardley Map (where to play) |
| Goal cascade | OKRs (Doerr) |
| Vision narrative | Amazon-style PR/FAQ, future press release |
| Inputs measurement | Mixpanel / Amplitude / PostHog |
| Comms | Notion / Coda one-pager + Loom video |

## Prerequisites
- Clear primary customer and the job they hire the product for.
- Business model clarity (how value converts to revenue).
- Access to product analytics and willingness to instrument new events.
- Executive sponsor empowered to ratify and defend the NSM.

## Instructions
1. **Write the vision narrative** (≤300 words). Future state, customer in their own words, why this matters now. Format: future press release or PR/FAQ. This is the qualitative anchor.
2. **Define candidate NSMs.** Each candidate must pass all three Amplitude tests:
   - Reflects *customer value delivered* (not effort or activity).
   - Is a *leading indicator* of long-term revenue.
   - Is *measurable at the event level*, with clear units and cadence.
3. **Stress-test candidates** against perverse incentives ("if we maximized this only, what breaks?"). Eliminate any NSM that drives a behavior we would not endorse.
4. **Pick one.** A single NSM. Document the rejected candidates and *why*.
5. **Decompose into L1 inputs** — 3-5 factors a team can influence: typically *breadth × depth × frequency × efficiency* of the value moment.
6. **Decompose L1 → L2 leading signals** that teams move weekly (activation, time-to-value, error rate, retention curve shape).
7. **Set the time horizon.** 3-5 years for vision, 12 months for NSM target, quarter for L2.
8. **Cascade to OKRs.** Each team's quarterly OKRs ladder to one or more L1 inputs.
9. **Instrument & baseline.** Ship the events, publish the dashboard, name the data owner.
10. **Socialize.** All-hands, README in the repo, embed in brief and review templates. Re-affirm annually.

### NSM Statement Template
```
North Star: <verb> <unit of value> per <actor> per <cadence>
  e.g., "Weekly content units published per active creator"
Inputs:
  L1: breadth — <metric>
  L1: depth — <metric>
  L1: frequency — <metric>
  L1: efficiency — <metric>
Guardrails: <counter-metrics>
Horizon: vision 3-5y · NSM target 12m · L2 quarterly
```

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| NSM = revenue / DAU | Lags or measures activity, not value | Use a leading proxy of value delivered |
| Multiple "north stars" | Defeats the point | One metric; others are inputs |
| Vision = adjectives | Inspires nothing, decides nothing | Concrete narrative + measurable NSM |
| NSM teams cannot influence | Demoralizing | Ensure L1 inputs are owned weekly |
| No perverse-incentive check | Creates dark patterns | Run the "maximize-only" thought experiment |
| Set and forget | Drifts from strategy | Annual re-affirmation; quarterly L2 review |

## Output Format
- `north-star.md`: vision narrative, NSM statement, metric tree, guardrails, horizons, owner, ratification date.
- Dashboard link with NSM + L1 + guardrails.
- Loom or all-hands recording explaining the choice and rejected alternatives.
- Linked from design brief, OKR doc, and onboarding.

## Authoritative References
- Amplitude — North Star Playbook (free book): https://amplitude.com/books/north-star
- Sean Ellis & Morgan Brown — *Hacking Growth*: https://www.hackinggrowth.com/
- John Doerr — Measure What Matters (OKRs): https://www.whatmatters.com/
- Strategyzer — Value Proposition Canvas: https://www.strategyzer.com/library/the-value-proposition-canvas
- Amazon — Working Backwards / PR-FAQ: https://www.workingbackwards.com/
- Reforge — North Star Frameworks: https://www.reforge.com/

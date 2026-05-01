---
name: a-b-test-design
description: Design statistically rigorous A/B tests with falsifiable hypotheses, MDE-driven sample sizes, guardrails, SRM checks, and segment analysis to produce trustworthy decisions.
---
# A/B Test Design
A repeatable blueprint for online controlled experiments that resist false positives, peeking, and novelty effects.

## When to Use
- A design change has a measurable behavioral outcome (conversion, retention, task time).
- Traffic is sufficient to detect a meaningful effect within 1–4 weeks.
- A reversible rollout via feature flag is possible.
- You must isolate the impact of one variable from confounding launches.
- Stakeholders disagree on direction and need evidence, not opinion.
- Risk of regression on a North Star metric (NSM) is non-trivial.

## Stack Baseline (2026)
- **Experimentation:** Optimizely, Statsig, LaunchDarkly Experiments, GrowthBook.
- **Flags & rollout:** LaunchDarkly, Statsig, Unleash.
- **Analytics:** Amplitude, Mixpanel, GA4, internal warehouse + dbt.
- **Design surface:** Figma Variants/Variables for variant assets; Code Connect to map to production components.
- **Stats helpers:** Evan Miller / Statsig calculators; sequential testing (mSPRT, Bayesian) for early-stop safety.

## Prerequisites
- Defined NSM and 2–3 guardrail metrics (latency, error rate, churn proxy).
- Event instrumentation reviewed and QA'd in staging.
- Randomization unit chosen (user, session, account) and documented.
- Baseline conversion rate and variance from the last 28 days.
- Pre-registered analysis plan reviewed before traffic ramp.

## Instructions
1. **Write a falsifiable hypothesis.** Use:
   `If we change [X] for [users Y], then [primary metric Z] will move by [Δ ≥ MDE] within [window], because [mechanism].`
   Reject vague "improve UX" framings.
2. **Pick the Minimum Detectable Effect (MDE).** Smallest lift that changes a business decision. Smaller MDE → larger sample.
3. **Compute sample size per variant** (two-proportion, α=0.05, power=0.8):
   $$ n = \frac{2\,(Z_{1-\alpha/2}+Z_{1-\beta})^2 \, p(1-p)}{\Delta^2} $$
   For α=0.05, power=0.8: `n ≈ 16 · p(1-p) / Δ²` per arm. Multiply by exposure rate to get required traffic and runtime (cover ≥1 full weekly cycle).
4. **Define metrics tier.**
   - Primary (1): the hypothesis metric.
   - Secondary (2–4): mechanism checks.
   - Guardrails (2–3): NSM, p95 latency, crash/error rate, support tickets.
5. **Specify segments up front** (new vs returning, device, locale, plan). Pre-register or treat as exploratory.
6. **Configure the flag.** Mutually exclusive variants, sticky bucketing on stable ID, 50/50 (or holdback if risky), exclude bots/internal users.
7. **Run an A/A pre-flight** (or simulate) to confirm no SRM and stable variance.
8. **Health checks during run:**
   - **SRM check:** chi-square on observed vs expected allocation; p<0.001 → stop and debug.
   - No peeking with fixed-horizon stats; if you must peek, use sequential/Bayesian methods.
   - Watch guardrails daily; auto-kill thresholds defined.
9. **Stop at planned sample size or pre-set sequential boundary.** Do not stop early on a "win".
10. **Analyze:** primary metric with CI, guardrails, then segments. Discount underpowered segment claims. Flag novelty (compare week 1 vs week 2+).
11. **Decide:** Ship / Kill / Iterate / Re-run. Document the decision and ship the flag config.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Peeking and early stopping | Inflates false-positive rate well above 5% | Pre-commit sample size or use sequential testing |
| Ignoring SRM | Bucketing bug invalidates the entire result | Automated SRM alert at p<0.001 |
| HARKing across segments | Multiple comparisons manufacture "wins" | Pre-register segments; Bonferroni/FDR on extras |
| No guardrails | Ship a conversion lift that tanks retention | Always pair NSM with counter-metrics |
| Confounded launches | Two changes shipped together, can't attribute | One variable per test or factorial design |
| Novelty/primacy effect | Week-1 lift fades | Run ≥2 weekly cycles; compare cohorts over time |
| Shared randomization units | Cross-contamination between variants | Cluster randomize (account/org) when needed |

## Output Format
A test plan doc containing: hypothesis, MDE + sample-size math, randomization unit, allocation, primary/secondary/guardrail metrics, segments, runtime window, SRM/stop rules, decision criteria, owner, and post-launch readout template.

## Authoritative References
- https://exp-platform.com/Documents/2017-08KDDExPThanksgivingTutorial.pdf
- https://www.evanmiller.org/how-not-to-run-an-ab-test.html
- https://docs.statsig.com/experiments-plus/sample-size-calculator
- https://www.microsoft.com/en-us/research/group/experimentation-platform-exp/
- https://docs.launchdarkly.com/home/experimentation
- https://www.optimizely.com/optimization-glossary/sample-size-calculator/

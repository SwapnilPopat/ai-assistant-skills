---
name: risk-assessment
description: Build and maintain an architectural risk register with likelihood, impact, owners, and mitigations using FMEA-style scoring. Use at major design milestones and on a recurring cadence for live systems.
---

# Architectural Risk Assessment

Risk that is not written down is not managed. A living risk register turns vague anxieties into prioritized, owned work items with explicit mitigations and triggers. Combine FMEA scoring with Cynefin to choose the right response: act, probe, or sense.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Scoring | FMEA (Severity x Likelihood x Detectability), 1-5 each, RPN = product |
| Framing | Cynefin domain per risk (Clear, Complicated, Complex, Chaotic) |
| Storage | `docs/risks/register.md` or Backstage scaffolder catalog |
| Cadence | Per ADR + monthly review + post-incident |
| Ownership | Single named owner, mitigation due date, review date |
| Escalation | Pre-defined RPN thresholds trigger sponsor review |

## When to Use
- Drafting or reviewing a significant ADR.
- Pre-launch readiness for a new service or major change.
- Post-incident, to capture residual risks surfaced by the event.
- Quarterly architecture review for live systems.

## Prerequisites
- Risk register file or tool with known schema and owners.
- Defined RPN thresholds and escalation paths.
- Access to incident history, SLO burn data, and dependency map.
- Stakeholder list (engineering, security, SRE, product, compliance).

## Instructions

```mermaid
flowchart LR
  A[Identify risks] --> B[Score S x L x D = RPN]
  B --> C[Place on Cynefin]
  C --> D{RPN >= threshold?}
  D -- yes --> E[Assign owner + mitigation]
  D -- no --> F[Accept + monitor]
  E --> G[Track to closure]
  G --> H[Re-score on review]
  F --> H
```

1. **Identify risks.** Use pre-mortem, dependency map, threat model, and incident retros as input. Phrase each risk as cause -> event -> consequence.
2. **Score with FMEA.** Severity (1-5), Likelihood (1-5), Detectability (1-5; 5 = hard to detect). RPN = S x L x D. Calibrate the team on a shared rubric.
3. **Classify with Cynefin.** Clear/Complicated -> standard mitigations. Complex -> probe via spike or POC. Chaotic -> stabilize first, mitigate later.
4. **Decide response.** Avoid, Reduce, Transfer, Accept. Record explicit rationale and residual risk after mitigation.
5. **Assign a single owner.** No shared ownership. Set a mitigation due date and a review date.
6. **Wire detection.** For each high-RPN risk, define an SLI/alert that fires before consequence materializes.
7. **Review on cadence.** Monthly walkthrough; close, re-score, or escalate. Post-incident: add new entries within 5 business days.
8. **Escalate by threshold.** RPN >= 60 -> sponsor sign-off; RPN >= 100 -> stop-the-line review.

### Risk Register Row Template

```markdown
| ID | Risk (cause -> event -> consequence) | S | L | D | RPN | Cynefin | Response | Owner | Mitigation | Detection SLI | Due | Review | Status |
|----|--------------------------------------|---|---|---|-----|---------|----------|-------|------------|---------------|-----|--------|--------|
| R-014 | Region-pinned DB -> AZ outage -> 30 min RPO breach | 5 | 2 | 3 | 30 | Complicated | Reduce | @sre-lead | Multi-AZ replica + tested failover | replica_lag_seconds | 2026-06-30 | 2026-09-30 | Open |
```

### Pre-Mortem Prompt

```markdown
Imagine it is 6 months from launch and this system has failed badly.
1. What does the failure look like to users?
2. What chain of events led there?
3. Which signals would have warned us, and when?
4. What is the cheapest mitigation that breaks the chain?
```

## Common Pitfalls
| Pitfall | Symptom | Mitigation |
| --- | --- | --- |
| Risk theatre | Long register, no closure | Owner + due date + monthly review |
| Uncalibrated scoring | Everything is a 5 | Shared rubric with examples; calibrate quarterly |
| Mitigation without detection | Surprise incident on "mitigated" risk | Require an SLI/alert per high-RPN entry |
| Shared ownership | Nothing moves | Single named owner per risk |
| Static register | Drifts from reality | Re-score after every incident or major change |

## Output Format
- `docs/risks/register.md` with the table above, version controlled.
- High-RPN risks linked from related ADRs.
- Monthly review notes (decisions, closures, escalations).
- Detection SLIs registered in the observability stack.

## Authoritative References
- Michael Nygard, "Release It!" 2nd ed. - stability patterns and risk
- IEC 60812:2018 - FMEA standard
- Cynefin framework, Dave Snowden - https://thecynefin.co
- Gary Klein, "Performing a Project Pre-Mortem" (HBR)
- ThoughtWorks Technology Radar Vol 31 (2026) - Pre-mortems (Adopt)

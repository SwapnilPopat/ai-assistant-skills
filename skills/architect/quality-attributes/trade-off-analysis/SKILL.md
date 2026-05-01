---
name: trade-off-analysis
description: Run ATAM-style architectural trade-off analysis across ISO/IEC 25010:2023 quality attributes. Use when proposing or comparing architectural options that affect more than one quality attribute.
---

# Trade-off Analysis

Quality attributes compete: latency vs. cost, security vs. usability, consistency vs. availability. Make the conflict explicit, score scenarios against tactics, and let stakeholders sign off on the residual risk.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Quality model | ISO/IEC 25010:2023 |
| Method | ATAM (lightweight), CBAM for cost-benefit |
| Scenario format | Source / Stimulus / Environment / Artifact / Response / Measure |
| Decision capture | MADR 4.x ADRs in repo |
| Fitness functions | ArchUnit, Conftest, OPA, custom k6 SLO checks |
| Visualization | C4 + Structurizr DSL, Mermaid quadrantChart |
| Risk register | GitHub Issues with `risk:` label, exported to CSV |

## When to Use
- Multiple viable designs exist (sync vs. event-driven, monolith vs. cells).
- A non-functional requirement is being relaxed or tightened.
- Cross-cutting changes (auth, multi-region, tenancy) touch >2 services.
- Pre-commit checkpoint before an ADR is finalized.

## Prerequisites
- Prioritized quality attribute requirements (top 5-7 from utility tree).
- Baseline architecture documented in C4 L1/L2.
- Stakeholder roster (business, security, SRE, finance, product).

## Instructions

### 1. Build the utility tree
Cluster QAs from ISO 25010:2023 (Functional Suitability, Performance Efficiency, Compatibility, Interaction Capability, Reliability, Security, Maintainability, Flexibility, Safety) and weight each leaf scenario H/M/L for business impact and architectural risk.

```mermaid
graph TD
  U[Utility] --> P[Performance]
  U --> R[Reliability]
  U --> S[Security]
  U --> C[Cost]
  P --> P1[p99 checkout < 300ms @ 5k rps - H,H]
  R --> R1[99.95% monthly - H,M]
  S --> S1[PII encrypted in use - H,H]
  C --> C1[< $0.004 per order - M,M]
```

### 2. Express scenarios in the 6-part form
```yaml
id: PERF-01
source: external customer
stimulus: submit checkout
environment: peak Black Friday, 5000 rps
artifact: checkout-service
response: order accepted, async fulfillment queued
measure: p99 <= 300 ms, error rate < 0.1%
```

### 3. Enumerate tactics per option
For each candidate architecture, list the tactics applied (caching, bulkhead, replication, sharding, CQRS, async, rate-limit) and which scenarios they support or harm.

### 4. Score with a weighted matrix
| Scenario (weight) | Option A: Sync REST | Option B: Event-driven | Option C: Cells + CQRS |
| --- | --- | --- | --- |
| PERF-01 (0.30) | 2 | 4 | 5 |
| REL-01  (0.25) | 2 | 4 | 5 |
| SEC-01  (0.20) | 4 | 3 | 4 |
| COST-01 (0.15) | 5 | 4 | 2 |
| MAINT-01(0.10) | 5 | 3 | 2 |
| Weighted total | 3.05 | 3.75 | 4.05 |

### 5. Identify sensitivity, trade-off, risk, non-risk points
- Sensitivity: cache TTL drives both PERF-01 and consistency.
- Trade-off: cells improve PERF/REL but worsen COST/MAINT.
- Risk: no chaos test for region failover yet.
- Non-risk: TLS 1.3 everywhere is already enforced.

### 6. Encode decisions as ADRs and fitness functions
```bash
# fitness: cap p99 latency in CI
k6 run --vus 200 --duration 5m tests/checkout.js \
  --summary-export=summary.json
jq '.metrics.http_req_duration["p(99)"] < 300' summary.json
```

### 7. Review with stakeholders, log residual risks
Record in MADR ADR; link risks to owners and review dates. Re-run analysis when any weight, tactic, or measured value drifts >20%.

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Scoring options before scenarios are weighted | Anchors on favorite design | Lock weights with stakeholders first |
| Using vague QAs ("fast", "secure") | Cannot test or refute | Force 6-part scenarios with measures |
| Ignoring cost as a QA | Architecture wins board, loses CFO | Always include FinOps unit-cost scenarios |
| One-shot ATAM with no follow-up | Decisions rot | Re-evaluate per quarter or per major release |
| Confusing sensitivity with trade-off | Misallocates mitigation budget | Apply ATAM definitions strictly |

## Output Format
- `docs/architecture/qa-utility-tree.md`
- `docs/architecture/scenarios/*.yaml`
- `docs/adr/NNNN-trade-off-<topic>.md` (MADR)
- `docs/architecture/trade-off-matrix.md` with weighted scores
- Risk register entries with owner + review date

## Authoritative References
- [ISO/IEC 25010:2023](https://www.iso.org/standard/78176.html)
- [SEI ATAM Technical Report](https://insights.sei.cmu.edu/library/architecture-tradeoff-analysis-method-collection/)
- [MADR ADR Template](https://adr.github.io/madr/)
- [Structurizr DSL](https://docs.structurizr.com/dsl)
- [Building Evolutionary Architectures, 2nd ed.](https://evolutionaryarchitecture.com/)

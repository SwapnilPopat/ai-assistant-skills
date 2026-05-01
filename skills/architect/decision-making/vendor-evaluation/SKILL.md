---
name: vendor-evaluation
description: Run a structured vendor evaluation with weighted scoring matrix, RFP, TCO model, lock-in risk analysis, and exit strategy. Use when selecting a SaaS, PaaS, or commercial software vendor with material contractual commitment.
---

# Vendor Evaluation

Vendor selection is a multi-year commitment masquerading as a purchase. Evaluate vendors against weighted criteria with documented evidence, model 3-year TCO, and negotiate the exit before signing - not at renewal. The artifact that survives is an ADR backed by a scorecard and a contracted exit clause.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Process | RFI -> shortlist -> RFP -> POC -> negotiation -> ADR |
| Scoring | Weighted matrix with stakeholder-assigned weights |
| Cost | 3-year TCO incl. egress, integration, on-call, exit |
| Security | OpenSSF Scorecard, SOC 2 Type II, ISO 27001, CAIQ |
| Lock-in | Data portability, API openness, schema export, SLA termination |
| Decision artifact | ADR + scorecard + signed exit terms |

## When to Use
- New SaaS or PaaS commitment with annual spend > defined threshold.
- Replacing or consolidating an existing vendor at renewal.
- Procurement for regulated workloads (PCI, HIPAA, GDPR, DORA).
- Strategic infrastructure choices (cloud, identity, observability, data platform).

## Prerequisites
- Capability requirements written down (functional + NFR + compliance).
- Stakeholder map: sponsor, security, SRE, finance, legal, end users.
- Defined evaluation timebox (typically 6-10 weeks end to end).
- Sample workload and dataset for POC (see `proof-of-concept-plan`).
- Procurement and legal engaged from day one.

## Instructions

```mermaid
flowchart LR
  A[Requirements + weights] --> B[RFI to long list]
  B --> C[Shortlist 3-5]
  C --> D[RFP + security questionnaire]
  D --> E[POC against your data]
  E --> F[Score + TCO + lock-in]
  F --> G[Negotiate exit + price]
  G --> H[ADR + signed contract]
  H --> I[Onboarding + KPIs]
```

1. **Codify requirements and weights.** Functional, NFR, security, commercial. Stakeholders assign weights *before* seeing vendors to avoid bias.
2. **Issue an RFI to a long list.** Short questionnaire; eliminate vendors that fail must-haves (data residency, certifications, scale).
3. **Shortlist 3-5 and send the RFP.** Include security questionnaire (CAIQ or SIG Lite), reference customers, sample SLA, sample DPA, exit clause draft.
4. **Run a timeboxed POC.** Use real anonymized data and the scorecard's NFR criteria. Do not let the vendor drive the demo.
5. **Score with evidence.** Each cell of the matrix cites the source (RFP answer, POC metric, reference call). No unsupported scores.
6. **Model 3-year TCO.** License, integration, on-call, training, egress, exit cost. Stress-test with 2x growth scenario.
7. **Assess lock-in and design the exit.** Data export format, retention after termination, IP rights, transition assistance, source escrow if material.
8. **Negotiate and decide.** Use scorecard + TCO to anchor pricing. Record the choice and the exit terms in an ADR; schedule first review at month 6.

### Weighted Scoring Matrix Template

```markdown
| Criterion (weight%)            | Vendor A | Vendor B | Vendor C | Evidence |
|--------------------------------|----------|----------|----------|----------|
| Functional fit (20)            | 4        | 5        | 3        | RFP Q12, POC test 4 |
| NFR: p95 latency (10)          | 5        | 4        | 4        | POC k6 run 2026-04-15 |
| Security & compliance (15)     | 5        | 5        | 3        | SOC2 Type II, CAIQ |
| 3-yr TCO (20)                  | 3        | 4        | 5        | TCO model v3 |
| Lock-in / portability (15)     | 4        | 2        | 4        | Export API + schema |
| Roadmap & viability (10)       | 4        | 5        | 3        | Reference calls |
| Support & SLA (10)             | 4        | 4        | 3        | SLA 99.95, 24x7 |
| Weighted total                 | 4.05     | 4.15     | 3.65     |          |
```

### Lock-in & Exit Checklist

```markdown
- [ ] Data export in open format (JSON/CSV/Parquet) on demand, no fee
- [ ] Schema and data dictionary documented
- [ ] Retention of exported data for >=90 days after termination
- [ ] No proprietary identifiers required in our domain model
- [ ] APIs covered by deprecation policy (>=12 months notice)
- [ ] Termination for convenience clause + pro-rata refund
- [ ] Transition assistance hours included in contract
- [ ] Source code escrow (if mission-critical, on-prem, or sole-supplier)
```

### TCO Model Sketch

```python
def vendor_tco(years, license_yr, integration_once, ops_fte, egress_yr, exit_cost, fte=220_000):
    return integration_once + exit_cost + years * (license_yr + egress_yr + ops_fte * fte)
```

## Common Pitfalls
| Pitfall | Symptom | Mitigation |
| --- | --- | --- |
| Demo-driven decision | Vendor controls narrative | POC on your data with scorecard NFRs |
| Weights set after scoring | Confirmation bias | Lock weights before vendor contact |
| Ignoring exit cost | Painful renewal leverage | Negotiate exit terms in initial contract |
| Security as afterthought | Late-stage veto | CAIQ + SOC 2 in RFI, not after shortlist |
| Single-stakeholder decision | Org rejects rollout | Cross-functional council signs the ADR |

## Output Format
- Scorecard (Markdown or sheet) with cited evidence per cell.
- 3-year TCO model with sensitivity analysis.
- Signed exit and portability clauses referenced in the ADR.
- ADR `NNNN-vendor-<capability>.md` with reversal triggers and review date.

## Authoritative References
- Gartner, "Magic Quadrant" + "Critical Capabilities" (per category, 2025-2026)
- CSA CAIQ v4 - https://cloudsecurityalliance.org/research/caiq
- OpenSSF Scorecard - https://securityscorecards.dev
- ThoughtWorks Technology Radar Vol 31 (2026) - "Negotiate the exit first" (Adopt)
- Forrester, "Total Economic Impact" methodology (TCO framing)
- Dan McKinley, "Choose Boring Technology" - vendor maturity heuristics

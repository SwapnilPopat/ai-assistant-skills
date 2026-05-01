---
name: build-vs-buy
description: Decide whether to build, buy, or adopt open source for a capability using a TCO and differentiation framework. Use when scoping new platform capabilities or replacing existing tooling.
---

# Build vs. Buy

Build-vs-buy decisions misallocate engineering capacity more than any other architectural choice. Frame the decision around strategic differentiation, total cost of ownership over a 3-5 year horizon, and switching cost - not headline license price. Default to "boring" off-the-shelf when the capability is non-differentiating.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Strategic lens | Wardley Mapping (Genesis -> Custom -> Product -> Commodity) |
| Cost model | 3-year TCO incl. ops, on-call, opportunity cost |
| Heuristic | "Choose Boring Technology" (McKinley) for commodity layers |
| OSS evaluation | CHAOSS health metrics, OpenSSF Scorecard >=7 |
| Differentiation test | Does it appear on the customer-visible value chain? |
| Decision artifact | ADR + scorecard committed to repo |

## When to Use
- New capability does not yet exist in the platform (auth, search, billing, feature flags).
- Existing custom system is consuming >20% of a team's capacity in maintenance.
- Vendor renewal or major version upgrade triggers re-evaluation.
- M&A integration forces consolidation of overlapping tools.

## Prerequisites
- Wardley Map of the value chain showing where the capability sits.
- Capacity data: current FTE cost on related maintenance.
- Two or more candidate vendors plus at least one OSS option.
- Defined non-functional requirements (SLO, residency, compliance).

## Instructions

```mermaid
flowchart TD
  A[Capability need] --> B{Differentiating?}
  B -- no --> C{Mature SaaS exists?}
  C -- yes --> D[Buy / SaaS]
  C -- no --> E{Healthy OSS?}
  E -- yes --> F[Adopt OSS + thin wrapper]
  E -- no --> G[Buy minimum viable + plan exit]
  B -- yes --> H{Core to moat?}
  H -- yes --> I[Build]
  H -- no --> J[Buy + extend via API]
```

1. **Locate the capability on a Wardley Map.** Commodity = buy; Custom-Built = build only if differentiating; Product = buy or adopt OSS.
2. **Apply the differentiation test.** Ask: would a customer pay more if we built this better than the market? If no, do not build.
3. **Score candidates.** Use the matrix below across Fit, TCO, Risk, Time-to-Value, Exit Cost. Weight by stakeholder.
4. **Model 3-year TCO.** Include licenses, infra, integration, training, on-call, and opportunity cost of engineers diverted from product work.
5. **Assess switching cost up front.** Document data export, API portability, and contractual exit clauses *before* signing.
6. **Run a timeboxed POC.** 2-4 weeks against the top two options with a falsifiable hypothesis (see `proof-of-concept-plan`).
7. **Record the decision as an ADR.** Include the scorecard, TCO model, and explicit reversal triggers.

### Scorecard Template

```markdown
| Criterion (weight)        | Build | Buy:VendorA | OSS:ProjectX |
|---------------------------|-------|-------------|--------------|
| Fit to NFRs (25%)         | 4     | 5           | 3            |
| 3-yr TCO (25%)            | 2     | 4           | 5            |
| Time-to-value (15%)       | 2     | 5           | 4            |
| Lock-in / exit cost (15%) | 5     | 2           | 4            |
| Differentiation (10%)     | 5     | 2           | 2            |
| Operational risk (10%)    | 3     | 4           | 3            |
| Weighted total            | 3.30  | 3.85        | 3.75         |
```

### TCO Quick Model (Python sketch)

```python
def tco(years, license_yr, infra_yr, eng_fte_yr, fte_cost=220_000):
    return years * (license_yr + infra_yr + eng_fte_yr * fte_cost)

build = tco(3, 0,        180_000, 2.5)   # 2.5 FTE ongoing
buy   = tco(3, 240_000,   60_000, 0.4)
oss   = tco(3, 0,        120_000, 1.2)
```

## Common Pitfalls
| Pitfall | Symptom | Mitigation |
| --- | --- | --- |
| Comparing license vs. zero | "Build is free" fallacy | Always include FTE + opportunity cost |
| Ignoring exit cost | Vendor lock-in surprise at renewal | Negotiate data egress + portable schemas |
| Building commodity capability | Slow roadmap, recruiting drag | Apply Wardley + differentiation test |
| POC theatre | Vendor-led demo, no falsifiable test | Run POC against your data with exit criteria |
| One-shot decision | Stale 3 years later | Schedule re-evaluation in the ADR |

## Output Format
- ADR `NNNN-build-vs-buy-<capability>.md` capturing decision and reversal triggers.
- Scorecard spreadsheet or Markdown table committed alongside ADR.
- TCO model (notebook or spreadsheet) with assumptions documented.

## Authoritative References
- Dan McKinley, "Choose Boring Technology" - https://boringtechnology.club
- Simon Wardley, "Wardley Maps" (Medium book, 2024 revision)
- ThoughtWorks Technology Radar Vol 31 (2026) - "Build for differentiation, buy for parity"
- OpenSSF Scorecard - https://securityscorecards.dev
- Gartner, "TCO Comparison: Build vs. Buy SaaS" (2025 update)

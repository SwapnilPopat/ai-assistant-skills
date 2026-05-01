---
name: cost-optimization
description: "Apply FinOps practices to architecture: unit economics, rightsizing, commitment portfolios, and carbon-cost tradeoffs. Use when designing for sustainable spend or running cost reduction initiatives."
---

# Cost Optimization

Treat cost as a first-class quality attribute with unit metrics, allocation, and accountability. Combine FinOps Foundation practices with cloud Well-Architected guidance and carbon-aware tradeoffs.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Framework | FinOps Foundation Framework 2025, FOCUS 1.1 spec |
| Allocation | Tags + cloud cost allocation tags + Kubecost / OpenCost |
| Rightsizing | Karpenter consolidation, VPA, ARM/Graviton4, Ampere |
| Commitments | Savings Plans / CUDs portfolio, Spot/Preemptible, capacity blocks |
| Storage | Tiering (S3 IA/Glacier IR), lifecycle policies, dedup/compression |
| Data | Columnar formats (Parquet), partitioning, query result caching |
| Serverless | Lambda SnapStart, ARM, idle scale-to-zero |
| Carbon | Cloud Carbon Footprint, AWS CCFT, GSF SCI |
| Reporting | Unit cost: $/order, $/MAU, $/inference; trend per release |

## When to Use
- Cloud spend growing faster than revenue.
- New service: design unit economics before launch.
- Annual commitment renewal.
- Carbon disclosure or sustainability target.

## Prerequisites
- Tagging policy and enforcement.
- Cost data in a queryable warehouse (FOCUS-compliant).
- Workload usage telemetry tied to business KPIs.

## Instructions

### 1. Establish unit economics
Define one or two unit metrics per service: `$/order`, `$/active-tenant`, `$/1K inferences`. Compute weekly; alert on deviation.

```mermaid
flowchart LR
  Bill[Cloud bill (FOCUS)] --> Alloc[Allocate by tag]
  Alloc --> Svc[Per-service cost]
  Usage[Business KPI] --> Unit[Unit cost]
  Svc --> Unit
  Unit --> Dash[Dashboard + alerts]
```

### 2. Allocate accurately
- Enforce mandatory tags (`team`, `service`, `env`, `cost-center`) via policy as code.
- Use OpenCost/Kubecost for shared cluster allocation.
- Adopt FOCUS 1.1 columns to compare across clouds.

### 3. Rightsize continuously
- Karpenter consolidation + spot for stateless workloads.
- VPA recommendations applied via PRs (not auto-apply on prod).
- Move to ARM/Graviton4 / Ampere where ISA-neutral; benchmark perf-per-dollar.

```yaml
# Karpenter NodePool with spot + ARM preference
apiVersion: karpenter.sh/v1
kind: NodePool
spec:
  template:
    spec:
      requirements:
        - { key: kubernetes.io/arch,           operator: In, values: [arm64, amd64] }
        - { key: karpenter.sh/capacity-type,   operator: In, values: [spot, on-demand] }
      taints: [{ key: spot, value: "true", effect: PreferNoSchedule }]
  disruption:
    consolidationPolicy: WhenEmptyOrUnderutilized
    consolidateAfter: 30s
```

### 4. Build a commitments portfolio
- Cover the stable baseline with 1y/3y commitments; cover spikes with on-demand/spot.
- Diversify across instance families to reduce lock-in.
- Re-balance quarterly using utilization heatmaps.

### 5. Optimize data and AI workloads
- Parquet + partitioning + min/max stats; cache query results.
- Lifecycle: hot -> warm -> cold; expire logs/artifacts on schedule.
- LLM: cache prompts/responses, batch, route small models first; track $/1K tokens per feature.

### 6. Trade off cost vs. carbon
Pick regions/times with lower carbon intensity when latency allows (see sustainability-design). Sometimes cheapest != greenest; record the chosen weighting in an ADR.

### 7. Govern with FinOps cadence
- Weekly: anomaly review with engineering owners.
- Monthly: unit-cost trend, top movers, savings backlog.
- Quarterly: commitment portfolio rebalance, architecture deep-dive.

```sql
-- FOCUS query: top 10 services by week-over-week growth
SELECT ServiceName,
       SUM(BilledCost) AS this_week,
       SUM(BilledCost) - LAG(SUM(BilledCost)) OVER (PARTITION BY ServiceName ORDER BY week) AS delta
FROM focus_billing
WHERE week BETWEEN current_week - 1 AND current_week
GROUP BY ServiceName, week
ORDER BY delta DESC LIMIT 10;
```

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| No unit metric | Spend grows invisibly with usage | $/business-unit dashboard |
| Over-committed Savings Plans | Pay for unused capacity | Cover baseline only, layer flexibility |
| Untagged resources | Cannot allocate or hold owners accountable | Enforce tags via OPA/Kyverno at admission |
| Auto-apply VPA on prod | Surprise restarts, SLO miss | Recommend mode + PR-based rollout |
| Race-to-cheap region ignores latency/carbon | UX or ESG regression | ADR weighing cost+carbon+latency |

## Output Format
- `docs/finops/unit-economics.md` per service
- `policies/` for tagging and rightsizing
- Karpenter / VPA configs in `deploy/`
- Quarterly commitment review doc
- ADR for region selection and carbon-cost tradeoff

## Authoritative References
- [FinOps Foundation Framework](https://www.finops.org/framework/)
- [FOCUS Specification](https://focus.finops.org/)
- [AWS Well-Architected Cost Pillar](https://docs.aws.amazon.com/wellarchitected/latest/cost-optimization-pillar/welcome.html)
- [Azure Well-Architected Cost Optimization](https://learn.microsoft.com/azure/well-architected/cost-optimization/)
- [OpenCost](https://www.opencost.io/)
- [Karpenter](https://karpenter.sh/)

---
name: finops
description: Apply FinOps Framework practices — visibility, allocation, optimization, and rate negotiation — across AWS, Azure, and GCP. Use when cloud spend is opaque, growing faster than usage, or lacks accountability per team or product.
---

# FinOps

FinOps makes cloud cost a shared engineering metric, not a finance afterthought. The goal isn't lowest spend — it's the best unit economics the business chose. Every workload owner sees their bill, their efficiency, and the next lever to pull.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Framework | FinOps Foundation Framework (Phases: Inform, Optimize, Operate) |
| Spec | FOCUS 1.2 (FinOps Open Cost & Usage Specification) |
| Data plane | AWS CUR 2.0 (Parquet) → S3, Azure Cost Management exports, GCP Billing BigQuery export |
| Warehouse | BigQuery / Snowflake / Databricks with FOCUS-conformed schema |
| Tooling | OpenCost (Kubernetes), Vantage, CloudZero, Finout, Apptio Cloudability, native cost explorers |
| Tagging | Mandatory `owner`, `cost-center`, `env`, `product`, `data-class`; enforced in IaC + SCP/Policy |
| Anomaly detection | Native (AWS Cost Anomaly, Azure Anomalies) or vendor; alert on % deviation per tag scope |
| Commitments | Savings Plans / RIs / CUDs reviewed monthly; 70–85% baseline coverage |

## When to Use
- Monthly cloud bill is a single number nobody can decompose.
- Spend growth outpaces traffic growth.
- No tag discipline; "untagged" is the largest cost center.
- Engineering teams have no budget signal in their workflow.
- About to negotiate an Enterprise Discount Program / MACC / CUD.

## Prerequisites
- Billing exports enabled to a queryable warehouse.
- Tagging policy drafted and at least one product team aligned.
- Executive sponsor for accountability changes (chargeback/showback).

## Inputs the Agent Should Gather
- Cloud(s) in use and account/subscription/project layout.
- Current tagging coverage (% cost tagged with `owner`).
- Top 10 services by spend.
- Existing commitments (RI/SP/CUD) and remaining term.
- Org structure for chargeback (cost centers, products, teams).

## Instructions

### 1. Inform — make spend visible per owner
- Conform billing data to FOCUS 1.2 in the warehouse.
- Build a dashboard with one row per `product` × `env`: cost, % MoM, unit cost (e.g., $/active user, $/1k requests).
- Backfill 13 months minimum to expose seasonality.

```sql
-- Example FOCUS query: top products by trailing 30d cost
SELECT
  Tags['product']  AS product,
  Tags['env']      AS env,
  SUM(EffectiveCost) AS cost_usd,
  SUM(UsageQuantity) AS usage
FROM focus_billing
WHERE ChargePeriodStart >= CURRENT_DATE - INTERVAL '30' DAY
GROUP BY 1, 2
ORDER BY cost_usd DESC
LIMIT 25;
```

### 2. Enforce tagging at the IaC boundary
```hcl
# Terraform: deny untagged resources via policy-as-code
resource "aws_organizations_policy" "require_tags" {
  name = "require-cost-tags"
  type = "TAG_POLICY"
  content = jsonencode({
    tags = {
      product     = { tag_key = { "@@assign" = "product" }, enforced_for = { "@@assign" = ["ec2:*","s3:*","rds:*"] } }
      cost-center = { tag_key = { "@@assign" = "cost-center" } }
      owner       = { tag_key = { "@@assign" = "owner" } }
    }
  })
}
```
Block deploys missing required tags (Conftest / OPA / Checkov in CI).

### 3. Optimize — work the highest-leverage lever first

| Lever | Typical savings | Effort |
| --- | --- | --- |
| Right-size idle / over-provisioned compute | 15–30% | Low |
| Storage tiering (S3 IA/Glacier, Blob Cool/Archive) | 20–60% on cold data | Low |
| Delete orphaned volumes, snapshots, IPs, load balancers | 2–10% | Low |
| Spot / Preemptible for stateless batch | 60–90% | Medium |
| Graviton / Ampere ARM migration | 20–40% on compute | Medium |
| Commitments (SP/RI/CUD) on stable baseline | 20–55% | Medium |
| Architectural: serverless for spiky, async for batch | 30–70% | High |
| Data egress redesign (PrivateLink, CDN, region affinity) | varies, often material | High |

### 4. Kubernetes cost allocation
Install OpenCost; export to the same warehouse. Allocate node cost to namespaces by request × runtime, then to teams via namespace labels. Surface idle (request − usage) per workload as the optimization signal.

### 5. Operate — embed FinOps in the SDLC
- Cost per PR estimate via Infracost in CI for IaC changes.
- Monthly business review per product: unit cost trend, top 3 anomalies, next 3 actions, owner.
- Anomaly alerts route to the owning team's channel, not finance.
- Commitment portfolio reviewed monthly; never let coverage drift below 70%.

### 6. Negotiate from data
Bring 12-month run-rate by service, planned migrations, and growth model to EDP/MACC/CUD talks. Discount tiers move on commitment shape (term, upfront, scope), not on volume alone.

## Common Pitfalls

| Pitfall | Why it bites | Fix |
| --- | --- | --- |
| Tagging policy without enforcement | Untagged spend grows silently | Block deploys in CI; SCP at org root |
| Chasing the cheapest service | Hidden egress / ops cost dominates | Compare total cost of ownership, including engineer time |
| Over-committing RIs/SPs early | Locked into wrong shape | Start at 70% of stable baseline; layer commitments |
| Ignoring data transfer | Often 10–20% of bill, invisible | Map egress flows; PrivateLink / CDN / region affinity |
| Finance owns FinOps | No engineering action | Embed FinOps in engineering on-call / planning |
| Optimizing dev/test only | Production is 80% of spend | Prioritize by absolute dollars |

## Output Format
1. Current state: total spend, top 10 services, tagging coverage %.
2. Unit cost dashboard spec (metric, denominator, owner).
3. Top 5 optimization actions ranked by $/effort with owner and date.
4. Tag policy + enforcement mechanism.
5. Commitment recommendation with coverage % and break-even.
6. Operating cadence (who reviews what, how often).

## Abort Criteria
- No billing export available — fix data plane first.
- No engineering buy-in — escalate sponsorship; FinOps fails as a finance-only program.

## Related Skills
- `../cloud-solution-architect/SKILL.md` — architectural cost levers
- `../../architect/quality-attributes/slo-error-budgets/SKILL.md` — reliability vs cost tradeoff
- `../../tech-lead/engineering-excellence/` — embedding cost in eng practice

## Authoritative References
- FinOps Foundation — Framework, Capabilities, Personas
- FOCUS 1.2 specification (finops.org/focus)
- AWS Well-Architected — Cost Optimization Pillar
- Azure Well-Architected — Cost Optimization
- Google Cloud Architecture Framework — Cost Optimization
- OpenCost project documentation

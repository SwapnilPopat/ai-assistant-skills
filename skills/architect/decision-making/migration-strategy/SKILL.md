---
name: migration-strategy
description: Plan and execute system migrations using Strangler Fig, dual-write, parallel run, and Gartner 7Rs cutover patterns. Use when moving workloads between platforms, clouds, datastores, or runtime versions.
---

# Migration Strategy

A migration is a series of small, reversible cutovers - not a flag day. Anchor the plan in the Gartner 7Rs to choose the right disposition per workload, then apply Strangler Fig and dual-write patterns to keep the system in production throughout. Optimize for reversibility first, throughput second.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Disposition framework | Gartner 7Rs (Retire, Retain, Rehost, Relocate, Repurchase, Replatform, Refactor) |
| Traffic shaping | Service mesh (Istio/Linkerd) or ALB weighted target groups |
| Data sync | CDC (Debezium), dual-write + outbox, AWS DMS / GCP DMS |
| Consistency check | Reconciliation jobs + checksum sampling |
| Rollback | Feature flags (OpenFeature) + reverse-replication ready |
| Observability | OpenTelemetry across both estates; SLO budgets per slice |

## When to Use
- Cloud or region migration (lift-and-shift, replatform, refactor).
- Datastore swap (e.g., self-managed Postgres -> managed; SQL -> document).
- Runtime upgrade with breaking changes (Java 8 -> 21, Node 16 -> 22).
- Multi-tenant SaaS consolidation or regional split for residency.

## Prerequisites
- Workload inventory with dependencies and data volumes.
- 7Rs disposition agreed per workload.
- SLOs and error budgets defined for the migration window.
- Network path validated (latency, throughput, egress cost).
- Rollback plan with explicit decision points and owners.

## Instructions

```mermaid
flowchart LR
  A[Inventory + 7Rs] --> B[Pilot slice]
  B --> C[Bidirectional data sync]
  C --> D[Dark launch on target]
  D --> E[Shadow reads]
  E --> F[Canary writes 1%-10%-50%]
  F --> G{SLOs healthy?}
  G -- no --> H[Rollback flag]
  G -- yes --> I[100% cutover]
  I --> J[Reverse-sync window]
  J --> K[Decommission source]
```

1. **Classify with the 7Rs.** Per workload pick one: Retire, Retain, Rehost, Relocate, Repurchase, Replatform, Refactor. Record rationale in an ADR.
2. **Pick a thin pilot slice.** One bounded context, low volume, internal users first. Use it to validate tooling, runbooks, and rollback.
3. **Establish bidirectional data sync.** CDC from source to target during cutover; reverse channel ready so rollback does not lose writes.
4. **Dark launch on target.** Deploy new stack with production config but no live traffic. Run synthetic tests and warmup.
5. **Shadow then canary.** Mirror reads to target and diff. Then shift writes 1% -> 10% -> 50% -> 100% with automatic rollback on SLO burn.
6. **Reconcile continuously.** Run checksum jobs (row counts, hash buckets) and alert on divergence above threshold.
7. **Cut over and freeze.** At 100%, keep reverse-sync running for a defined window (e.g., 7 days) before decommissioning the source.
8. **Decommission.** Revoke credentials, snapshot for retention, terminate infra, close the ADR with actuals vs. plan.

### Dual-Write with Outbox (pseudo)

```sql
BEGIN;
  INSERT INTO orders(...) VALUES (...);
  INSERT INTO outbox(aggregate, payload, target)
    VALUES ('order', :payload, 'target_cluster');
COMMIT;
-- Relay process publishes outbox rows to the target with at-least-once delivery.
```

### Cutover Runbook Skeleton

```markdown
## Cutover: <slice>
- T-7d: Freeze schema changes on source
- T-1d: Final reconciliation; sign-off
- T-0:  Flip flag `traffic.target=100`; monitor SLOs for 60 min
- T+1h: Decision point - keep or rollback
- T+7d: Stop reverse-sync; mark source read-only
- T+14d: Decommission source
```

## Common Pitfalls
| Pitfall | Symptom | Mitigation |
| --- | --- | --- |
| Big-bang weekend cutover | High blast radius, long rollback | Slice + canary with auto-rollback |
| No reverse-sync | Writes lost on rollback | Bidirectional CDC during cutover window |
| Skipping reconciliation | Silent data drift | Checksum jobs + divergence SLI |
| Underestimating egress cost | Surprise cloud bill | Model data transfer in TCO upfront |
| Missing 7Rs decision | "Lift and shift" becomes "lift and regret" | Force a 7Rs choice per workload, recorded as ADR |

## Output Format
- Workload inventory with 7Rs disposition and owners.
- Per-slice ADR + runbook with rollback decision points.
- Reconciliation dashboard (divergence, lag, error budget burn).
- Decommission report with actuals vs. plan.

## Authoritative References
- Gartner, "7 Rs of Cloud Migration" (refreshed 2025)
- Martin Fowler, "Strangler Fig Application" - https://martinfowler.com/bliki/StranglerFigApplication.html
- AWS, "Database Migration Best Practices" (2025)
- ThoughtWorks Technology Radar Vol 31 (2026) - CDC with Debezium (Adopt), Dual-write outbox (Adopt)
- Pini Reznik et al., "Cloud Native Transformation" (O'Reilly)

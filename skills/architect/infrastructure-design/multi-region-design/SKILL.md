---
name: multi-region-design
description: Architect multi-region systems with explicit RPO/RTO, data replication topology, and failover automation. Use when designing for regional resilience, low global latency, or data sovereignty.
---

# Multi-Region Design

Multi-region is a cost and complexity decision, not a checkbox. Pick a topology that matches your RPO/RTO, consistency needs, and regulatory boundaries; then prove it with regular failover drills.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Global routing | Route 53 ARC, Azure Front Door, Cloud Load Balancing with Anycast |
| Active-active data | Aurora DSQL, Spanner, CockroachDB 24, DynamoDB Global Tables |
| Async replication | Aurora Global, Cosmos DB multi-region, GCS dual/multi-region |
| Eventing | MSK MirrorMaker 2, Confluent Cluster Linking, EventBridge global endpoints |
| CRDTs | Redis CRDB, Riak, Yjs/Automerge for collaborative state |
| Failover orchestration | Route 53 ARC routing controls, Azure Traffic Manager, Argo Workflows |
| Chaos | AWS FIS, Azure Chaos Studio, Gremlin, LitmusChaos |

## When to Use
- RTO < 1 hour or RPO < 5 minutes for tier-0 services.
- Global users requiring < 100 ms p95 latency.
- Regulatory data residency (EU, India, KSA, China).
- Cloud-region SLA insufficient for business continuity.

## Prerequisites
- Per-service RPO/RTO classification signed off by business owners.
- Data classification (sovereign, replicable, cacheable, ephemeral).
- Working single-region baseline with health checks and IaC.

## Instructions

### 1. Classify each service into a DR tier
Tier 0: active-active. Tier 1: warm standby (pilot light + scale-out). Tier 2: backup-restore. Don't pay active-active cost for tier 2 batch jobs.

### 2. Pick a topology

```mermaid
flowchart TB
  GSLB[Anycast / GSLB]
  GSLB --> RegionA[Region A: Active]
  GSLB --> RegionB[Region B: Active]
  RegionA <-->|sync or async replication| RegionB
  RegionA --> S3A[(Object Store A)]
  RegionB --> S3B[(Object Store B)]
  S3A <-->|CRR| S3B
```

| Pattern | Consistency | RPO | RTO | Cost |
| --- | --- | --- | --- | --- |
| Active-passive (cold) | Strong | hours | hours | $ |
| Pilot light | Strong | minutes | ~30 min | $$ |
| Warm standby | Strong | seconds | minutes | $$$ |
| Active-active | Eventual or strong (Spanner/DSQL) | ~0 | seconds | $$$$ |

### 3. Choose a replication strategy
Strong global consistency: Spanner, Aurora DSQL, CockroachDB. Eventual: DynamoDB Global Tables, Cosmos multi-master, S3 CRR. Conflict-prone domains (collaboration, counters): use CRDTs.

### 4. Route traffic
Latency-based routing for normal ops; health-based failover with composite alarms. Use Route 53 ARC routing controls to prevent split-brain when ops manually shifts traffic.

```hcl
resource "aws_route53_health_check" "region_a" {
  fqdn              = "a.api.example.com"
  type              = "HTTPS"
  port              = 443
  resource_path     = "/healthz/deep"
  failure_threshold = 3
  request_interval  = 10
}
```

### 5. Externalize regional config
Per-region endpoints, secrets, KMS keys live in regional config; never hardcode. Use Crossplane Compositions or Terraform workspaces per region.

### 6. Test failover quarterly
Game days with documented success criteria: RTO measured, data loss measured, customer impact measured. Use FIS to blackhole a region; never test on dev only.

### 7. Address data sovereignty
For EU/KSA/India, partition tenants by region with no cross-region replication for regulated fields; replicate metadata only.

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Active-active without conflict strategy | Lost updates, double bookings | CRDTs, single-writer per key, Spanner/DSQL |
| DNS TTL too high | Failover takes hours | TTL <= 60s on critical records, GSLB |
| Untested DR | Runbooks rot, RTO is fiction | Quarterly game days with FIS |
| Cross-region chatter | Latency + egress cost | Cell-based architecture, per-region read replicas |
| Shared global control plane | Single point of failure | Regionally isolated control planes |

## Output Format
- Tiering matrix (service x DR tier x RPO x RTO).
- Topology diagram with replication direction and lag SLOs.
- Failover runbook with decision tree and rollback steps.
- Game day report template.

## Authoritative References
- AWS Multi-Region Application Architecture and Route 53 ARC docs.
- Azure Mission-Critical Reference Architecture.
- Google Cloud Disaster Recovery Planning Guide.
- Spanner / Aurora DSQL / CockroachDB consistency papers.
- "Designing Data-Intensive Applications", Kleppmann (replication chapters).

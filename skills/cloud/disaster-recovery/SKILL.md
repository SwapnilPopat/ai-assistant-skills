---
name: disaster-recovery
description: Design and exercise disaster-recovery strategies — RTO/RPO targets, backup, multi-AZ/multi-region patterns, failover automation, runbooks, and game days — across AWS, Azure, and GCP. Use when defining resilience requirements, choosing a DR pattern, or proving the business continuity plan actually works.
---

# Disaster Recovery

A DR plan you have never executed is a hope, not a plan. The work is choosing the cheapest pattern that meets your real RTO/RPO, automating the failover, and rehearsing it on a calendar — so the first real failover is not the first failover.

## Stack Baseline (2026)

| Concern | AWS | Azure | GCP |
| --- | --- | --- | --- |
| DR reference | AWS Resilience Hub, Elastic DR | Azure Site Recovery, Backup | Backup & DR Service |
| DB replication | Aurora Global, RDS cross-region read replicas, DynamoDB Global Tables | Azure SQL active geo-replication, Cosmos DB multi-region | Cloud SQL cross-region replicas, Spanner multi-region, Firestore multi-region |
| Object replication | S3 CRR/SRR + Object Lock | Storage GRS/RA-GRS + immutability | GCS dual-region/multi-region + retention lock |
| Snapshots / images | EBS snapshots cross-region copy, AMI copy | Azure Backup vault cross-region restore | Persistent Disk snapshots multi-region |
| Traffic shifting | Route 53 health checks, Global Accelerator | Front Door, Traffic Manager | Cloud Load Balancing, global anycast |
| Secrets / keys | KMS multi-Region keys, Secrets Manager replication | Key Vault geo-redundancy, Managed HSM | Cloud KMS multi-region key rings |
| IaC for DR | Terraform / OpenTofu, CDK | Bicep, Terraform | Terraform |
| Chaos / drills | AWS FIS, Gremlin | Azure Chaos Studio | Chaos Mesh, custom |
| Observability | CloudWatch cross-region dashboards | Log Analytics workspaces, Azure Monitor | Cloud Monitoring scopes |

## When to Use
- Setting RTO/RPO for a new system, or auditing existing claims against reality.
- Regulator, customer, or executive asks "what happens if region X is down?".
- Backups exist but restore has never been timed.
- Migrating a system into a higher availability tier.
- Planning a multi-region rollout.

## Don't Use When
- The workload's true RTO is "next business week" and a single-AZ deploy with backups suffices — don't gold-plate.

## Prerequisites
- Workload inventory with criticality tier.
- Identity, network, and DNS already multi-region capable (or plan to make them so).
- Backup destination separate from source account/subscription/project (blast-radius).
- Monitoring and alerting on the source environment.

## Inputs the Agent Should Gather
- Business RTO and RPO per workload (in writing, signed off).
- Acceptable degraded-mode behavior (read-only? feature subset?).
- Data classification and residency constraints (can data leave region/country?).
- Cost envelope for DR posture.
- Existing backup tooling and retention policies.

## Instructions

### 1. Set RTO and RPO before choosing a pattern
Drive the conversation with the business owner, not the platform team. Capture per workload:
- **RTO** — how long can it be down?
- **RPO** — how much data can we lose?
- **Tier** — Tier 0 (mission-critical) → Tier 3 (best-effort).

### 2. Choose the cheapest DR pattern that meets the targets

| Pattern | Typical RTO | Typical RPO | Cost | When to use |
| --- | --- | --- | --- | --- |
| Backup & restore | hours – day | hours | $ | Tier 2/3, large data, tolerant workloads |
| Pilot light | tens of minutes | minutes | $$ | Tier 1/2, scale-up infra on failover |
| Warm standby | minutes | seconds–minutes | $$$ | Tier 1, scaled-down replica running |
| Multi-site active/active | seconds | ~0 (eventual) | $$$$ | Tier 0, customer-visible global services |

### 3. Make backups recoverable, not just present
- Encrypt with keys held outside the protected account.
- Immutable storage (Object Lock / immutability policy / Bucket Lock) for ransomware resilience.
- Copy across region and across account/subscription/project.
- 3-2-1 rule: 3 copies, 2 media classes, 1 off-site.
- Test restore monthly and time it; the metric is restored RTO, not "backup succeeded".

### 4. Automate failover, do not document it
```hcl
# Terraform: Route 53 failover record with health check
resource "aws_route53_health_check" "primary" {
  fqdn              = "primary.api.example.com"
  port              = 443
  type              = "HTTPS"
  resource_path     = "/healthz"
  failure_threshold = 3
  request_interval  = 10
}

resource "aws_route53_record" "api_primary" {
  zone_id        = var.zone_id
  name           = "api.example.com"
  type           = "A"
  set_identifier = "primary"
  failover_routing_policy { type = "PRIMARY" }
  health_check_id = aws_route53_health_check.primary.id
  alias { name = aws_lb.primary.dns_name zone_id = aws_lb.primary.zone_id evaluate_target_health = true }
}

resource "aws_route53_record" "api_secondary" {
  zone_id        = var.zone_id
  name           = "api.example.com"
  type           = "A"
  set_identifier = "secondary"
  failover_routing_policy { type = "SECONDARY" }
  alias { name = aws_lb.secondary.dns_name zone_id = aws_lb.secondary.zone_id evaluate_target_health = true }
}
```
Manual DNS edits during incidents miss the RTO every time.

### 5. Replicate stateful systems correctly
- **RDBMS:** synchronous within a region (AZs) + asynchronous cross-region. Accept eventual consistency for DR replicas.
- **NoSQL:** prefer multi-region native (DynamoDB Global Tables, Cosmos multi-region writes, Spanner).
- **Object storage:** cross-region replication with versioning + Object Lock.
- **Message queues:** durable + cross-region mirror or active-active brokers.
- **Caches:** treat as ephemeral; warm on failover, do not back up.

### 6. Plan the data-loss window
Document the exact RPO at the moment of failover for each datastore. RPO claims that ignore replication lag are fiction. Alert when lag > 50% of stated RPO.

### 7. Run a game day, on a schedule
- Quarterly minimum for Tier 0/1; annual for Tier 2.
- Real failover, not a tabletop, in a representative environment.
- Record:
  - Detected-to-decided time.
  - Decided-to-recovered time (the real RTO).
  - Actual data loss (the real RPO).
  - Issues found, owners, due dates.
- Failed game day is a finding, not a failure — that is the point.

### 8. Wire chaos engineering for steady-state confidence
Use AWS FIS / Azure Chaos Studio / Chaos Mesh to inject AZ failure, instance termination, latency, and dependency failure during business hours. Start in non-prod; graduate to prod with safeguards.

## Common Pitfalls

| Pitfall | Why it bites | Fix |
| --- | --- | --- |
| Backups never restored | "Restore failed" is discovered during the incident | Monthly timed restore test with metric |
| Backups in the same account/region as source | Ransomware or operator error wipes both | Separate account, immutable, cross-region |
| RTO/RPO set by IT without the business | Unaffordable or unnecessary | Joint decision in writing per workload |
| Manual failover runbook | Miss RTO; humans page humans | Automate health-check-driven failover |
| DR replica scaled identically to prod | Spend doubles for rare event | Pilot-light or warm-standby; auto-scale on failover |
| Cross-region tested only with traffic, not data | DB replication lag invalidates RPO | Test with mid-write failover; measure lag continuously |
| Forgotten dependencies (DNS, IdP, secrets) | Compute fails over but auth doesn't | DR scope includes identity, DNS, KMS, secrets |
| No game-day cadence | First real failover is the first failover | Calendared drills with executive accountability |

## Output Format
1. Per-workload tier, RTO, RPO (signed-off).
2. Chosen DR pattern with cost estimate vs alternatives.
3. Replication topology diagram (compute, data, identity, DNS, secrets).
4. Failover automation (IaC + health checks + traffic shifting).
5. Backup policy: encryption, immutability, retention, cross-account, restore SLA.
6. Game-day plan: scope, frequency, success criteria, escalation.
7. Observability: replication lag, health, RPO burn dashboards.
8. Runbook (concise, executable steps + the one command for emergency manual override).

## Abort Criteria
- Business will not commit RTO/RPO in writing — escalate; everything else is opinion.
- Single-region service with hard data residency and Tier 0 expectation — surface the contradiction and replan scope.
- No identity / DNS / secrets multi-region story — fix prerequisites first.

## Related Skills
- `../landing-zones/SKILL.md` — multi-account, immutable logging
- `../cloud-solution-architect/SKILL.md` — mission-critical patterns
- `../kubernetes-platform/SKILL.md` — Velero, multi-cluster
- `../../architect/quality-attributes/slo-error-budgets/SKILL.md`
- `../../security/incident-response/` — coordinated response
- `../../security/compliance-governance/` — regulatory recovery requirements

## Authoritative References
- AWS Well-Architected — Reliability Pillar; AWS Disaster Recovery whitepapers
- Microsoft — Azure Well-Architected Reliability; Azure Site Recovery and Backup docs
- Google Cloud Architecture Framework — Reliability; Backup & DR Service
- ISO 22301 — Business Continuity Management
- NIST SP 800-34 — Contingency Planning Guide
- The Site Reliability Workbook — Chapter on managing risk and reliability

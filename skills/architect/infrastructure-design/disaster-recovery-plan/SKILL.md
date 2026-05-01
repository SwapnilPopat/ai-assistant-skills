---
name: disaster-recovery-plan
description: Build a tested disaster recovery plan with tiered RPO/RTO, runbooks, and recurring game days. Use when defining BCP, preparing for audits, or after a near-miss incident exposed gaps.
---

# Disaster Recovery Plan

A DR plan is only real if it has been executed end-to-end in the last 90 days. Document tiers, automate failover, and rehearse with the actual people who would run it at 3am.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Backup | AWS Backup, Azure Backup, GCP Backup and DR, Veeam Kasten K10 |
| Snapshot orchestration | Velero 1.14, Kasten, native EBS/PD snapshots with lifecycle |
| Object durability | S3 Object Lock, GCS Bucket Lock, immutable backups |
| Failover orchestration | Route 53 ARC, Azure Site Recovery, custom Argo Workflows |
| Chaos / game days | AWS FIS, Azure Chaos Studio, Gremlin, LitmusChaos |
| Evidence / compliance | Drata, Vanta, AWS Audit Manager |

## When to Use
- Annual DR plan review or new compliance scope (SOC 2, ISO 27001, DORA).
- Post-incident retrospective revealed missing recovery capability.
- Migrating tier-0 services to a new platform or region.

## Prerequisites
- Business Impact Analysis (BIA) classifying services by tier.
- Owners assigned per service and per runbook.
- Working backups (verify restore, not just backup completion).

## Instructions

### 1. Define DR tiers and SLAs

| Tier | Examples | RPO | RTO | Strategy |
| --- | --- | --- | --- | --- |
| 0 | Auth, payments, checkout | < 1 min | < 5 min | Active-active multi-region |
| 1 | Core APIs, dashboards | < 15 min | < 1 hr | Warm standby |
| 2 | Reporting, batch | < 4 hr | < 8 hr | Pilot light |
| 3 | Internal tools | < 24 hr | < 24 hr | Backup-restore |

### 2. Map dependencies

```mermaid
flowchart LR
  Checkout --> Auth
  Checkout --> Payments
  Checkout --> Inventory
  Payments --> Stripe[(External: Stripe)]
  Auth --> IDP[(External: IdP)]
  Inventory --> DB[(Aurora Global)]
```

Tier of a service = max tier of its hard dependencies. Surface single points of failure (SPOFs).

### 3. Design for the failure
- AZ loss: automated, no human in the loop.
- Region loss: documented runbook, < 30 min decision SLA.
- Account/tenant compromise: isolated backup account with break-glass.
- Provider outage (CDN, DNS, IdP): fallback provider or graceful degradation.

### 4. Automate the failover

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Workflow
metadata: { generateName: failover-eu- }
spec:
  entrypoint: failover
  templates:
    - name: failover
      steps:
        - - { name: freeze-writes,  template: freeze }
        - - { name: promote-replica, template: promote }
        - - { name: shift-traffic,   template: arc-shift }
        - - { name: verify-slo,      template: verify }
```

### 5. Write runbooks people can actually use
One page. Decision tree at top. Commands copy-pasteable. Owner, escalation, comms template, rollback. Store in the runbook system, not a wiki nobody reads.

### 6. Rehearse on a schedule
- Tabletop quarterly with leadership.
- Live game day per tier-0 service quarterly using FIS / Chaos Studio.
- Annual full-region failover with customer comms drill.

### 7. Capture evidence
Time-stamped logs, screenshots, SLO graphs, RTO/RPO actually achieved. Feed into compliance reports and the next plan revision.

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Untested backups | Restores fail when it matters | Monthly automated restore test |
| Runbook in Confluence only | Inaccessible during outage | Mirror to status page / mobile-friendly store |
| Shared IAM between primary and DR | Compromise propagates | Isolated DR account, MFA-only break-glass |
| DNS-only failover | Cache TTLs delay | Combine GSLB + ARC + client retries |
| DR plan owned by ops alone | Business priorities mismatch | BIA signed by product/finance |

## Output Format
- DR tier matrix and dependency graph.
- Per-service runbook (markdown, < 2 pages).
- Game day calendar and post-exercise report template.
- Evidence binder for auditors.

## Authoritative References
- AWS Disaster Recovery of Workloads on AWS (whitepaper).
- Azure Mission-Critical Workloads / Azure Site Recovery docs.
- Google Cloud DR Planning Guide.
- ISO 22301; NIST SP 800-34 Rev 1; DORA RTS on operational resilience.

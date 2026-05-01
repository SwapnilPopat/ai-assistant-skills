---
name: cloud-architecture
description: Design cloud landing zones aligned to AWS/Azure/GCP Well-Architected pillars with account/subscription vending, guardrails, and FinOps. Use when starting a new cloud footprint or restructuring an unmanaged one.
---

# Cloud Architecture

A landing zone is the operating system of your cloud. Get account structure, identity, networking, and guardrails right once; everything else is faster and safer afterwards.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Account vending | AWS Control Tower + Account Factory for Terraform, Azure Landing Zones, GCP Org Policy + folder factory |
| Identity | AWS IAM Identity Center, Entra ID, Cloud Identity; OIDC federation to GitHub/GitLab |
| Guardrails | SCPs, Azure Policy, Org Policy, Config Conformance Packs |
| Networking | Cloud WAN / vWAN / NCC hubs (see `network-topology`) |
| Observability | CloudWatch + X-Ray, Azure Monitor, Cloud Operations; OTel everywhere |
| FinOps | AWS Cost Explorer + CUR 2.0, Azure Cost Mgmt + FOCUS, GCP Billing + FOCUS |
| Compliance | AWS Audit Manager, Defender for Cloud, Security Command Center |

## When to Use
- New cloud adoption or M&A integration.
- Migrating from a flat account to multi-account/multi-subscription.
- Cost or compliance audit revealed structural gaps.
- Platform engineering team forming or scaling.

## Prerequisites
- Org structure decision (BU, env, geo as OUs).
- Identity provider chosen as source of truth.
- Naming and tagging standard drafted.

## Instructions

### 1. Apply Well-Architected pillars
Operational excellence, security, reliability, performance, cost, sustainability. Score each workload, prioritize remediation by risk.

### 2. Org / account / subscription layout

```mermaid
flowchart TB
  Org[Organization Root]
  Org --> Sec[Security OU]
  Org --> Infra[Infrastructure OU]
  Org --> Wkld[Workloads OU]
  Org --> Sandbox[Sandbox OU]
  Sec --> LogArchive & Audit
  Infra --> Network & SharedServices
  Wkld --> Prod & NonProd
  Prod --> AppA-Prod & AppB-Prod
  NonProd --> AppA-Dev & AppA-Stage
```

Account-per-environment-per-app is the default. Sandboxes are auto-expiring.

### 3. Account vending

```hcl
module "account" {
  source  = "app.terraform.io/acme/account-factory/aws"
  version = "2.4.0"
  name    = "orders-prod"
  ou      = "Workloads/Prod"
  owner   = "team-orders"
  tags    = { cost_center = "CC-1234", data_class = "confidential" }
}
```

New accounts come pre-baked with CloudTrail, Config, GuardDuty, baseline IAM roles, and network attachment.

### 4. Identity and access
SSO via IdP -> permission sets / role assignments. Zero static IAM users. OIDC federation for CI; per-environment role assumption with session policies.

### 5. Guardrails as code
Preventive (SCPs / Azure Policy deny) for things you must never allow (public S3, region restrictions, root use). Detective (Config rules, Security Hub, Defender) for everything else.

### 6. Tagging and FinOps
Mandatory tags: `app`, `env`, `owner`, `cost_center`, `data_class`. Adopt FOCUS billing schema for cross-cloud cost analysis. Set anomaly detection + budget alerts per account.

### 7. Sustainability and modernization
Track carbon dashboards (AWS CCFT, Azure Sustainability, GCP Carbon Footprint). Prefer ARM/Graviton, spot, and serverless where viable.

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Single account | No blast-radius isolation, IAM sprawl | Multi-account with vending |
| IAM users with keys | Leaked credentials | SSO + OIDC federation, key rotation alarms |
| Tag chaos | Useless cost reports | Mandatory tag policy + CI enforcement |
| Manual guardrails | Drift, missed envs | SCP/Org Policy via IaC |
| Ignoring sustainability | Regulatory + brand risk | Track + report per workload |

## Output Format
- Org chart diagram with OUs and account naming convention.
- Guardrail catalog (SCP/Policy id, intent, severity).
- IAM permission set matrix per persona.
- FinOps dashboard mockup and tagging policy.

## Authoritative References
- AWS Well-Architected Framework (2025-2026 update) and Control Tower docs.
- Azure Cloud Adoption Framework + Enterprise-Scale Landing Zones.
- Google Cloud Architecture Framework + Landing Zone design.
- FinOps Foundation FOCUS 1.1 specification.
- ISO 27017 / NIST 800-53 Rev 5 cloud controls.

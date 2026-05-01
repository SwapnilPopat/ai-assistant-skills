---
name: landing-zones
description: Design multi-account/multi-subscription landing zones with guardrails, network topology, identity, and IaC baselines (AWS Control Tower / LZA, Azure Landing Zones / ALZ, GCP Cloud Foundation). Use when standing up a new cloud tenancy or remediating an unmanaged sprawl of accounts.
---

# Cloud Landing Zones

A landing zone is the opinionated, repeatable starting point for every workload. Done right, new teams get an account with networking, identity, logging, and guardrails in minutes — and the platform team can prove compliance without paging humans.

## Stack Baseline (2026)

| Concern | AWS | Azure | GCP |
| --- | --- | --- | --- |
| Reference | AWS Landing Zone Accelerator (LZA), Control Tower | Azure Landing Zones (ALZ) Bicep/Terraform | Cloud Foundation Toolkit, Cloud Foundation Fabric |
| Org boundary | AWS Organizations + OUs | Management Groups | Organization + Folders |
| Account / sub / project factory | Control Tower Account Factory, AFT | ALZ subscription vending | Project Factory |
| Identity | IAM Identity Center + external IdP | Entra ID + PIM | Cloud Identity / Workforce Identity Federation |
| Network hub | Transit Gateway + Cloud WAN | vWAN / Hub-Spoke | Network Connectivity Center / Shared VPC |
| Guardrails | SCPs, Control Tower controls, Config Conformance Packs | Azure Policy + initiatives | Org Policies + custom constraints |
| Logging | CloudTrail org trail → centralized S3, Security Hub | Diagnostic settings → Log Analytics + Sentinel | Aggregated sinks → BigQuery / SCC |
| Secrets / keys | KMS + per-account boundary | Key Vault + Managed HSM | Cloud KMS / external key manager |
| IaC | Terraform / OpenTofu / CDK | Bicep / Terraform | Terraform |
| Drift / compliance | Config + Audit Manager | Defender for Cloud + Policy compliance | SCC + Policy Analyzer |

## When to Use
- Greenfield cloud adoption.
- Multiple teams sharing a single account / subscription / project (blast radius problem).
- Compliance requires segregation (prod/non-prod, regulated/non-regulated).
- M&A integration of an unmanaged tenancy.
- Migrating from click-ops to platform-as-product.

## Prerequisites
- Executive mandate for the new operating model.
- Identity provider (Entra ID, Okta, Google) chosen as source of truth.
- Naming and tagging standards drafted.
- Network design decisions: hub-spoke vs mesh, on-prem connectivity model, IP plan.

## Inputs the Agent Should Gather
- Regulatory scope and data residency.
- Expected number of workloads / teams in 12 months.
- Existing connectivity (Direct Connect / ExpressRoute / Interconnect).
- Centralized vs federated security operating model.
- Tooling preference (vendor blueprint vs custom Terraform).

## Instructions

### 1. Define the OU / MG / Folder hierarchy
Keep it shallow. Group by lifecycle and trust boundary, not by team.

```
Root
├── Platform
│   ├── Management   (billing, identity, IaC pipelines)
│   ├── Security     (logs, audit, SIEM)
│   └── Network      (transit hub, DNS, firewalls)
├── Workloads
│   ├── Prod
│   ├── NonProd
│   └── Sandbox
└── Suspended / Quarantine
```

### 2. Vend accounts via a factory, never by hand
- Single Git repo with one PR per new account/subscription/project.
- Pipeline applies baseline: networking attachment, IAM roles, logging, default policies, budgets.
- Output: tenant gets an empty account with VPC peered to hub, SSO access, default budget alert.

### 3. Centralize identity
- Federate from corporate IdP (no local users).
- Permission sets per persona (Developer, Operator, Auditor, BreakGlass).
- Just-in-time elevation (PIM / IAM Identity Center session policies).
- Two break-glass accounts with hardware MFA, monitored for any login.

### 4. Network topology
Default to hub-and-spoke. Centralize egress and inspection.

```
Spoke VPC/VNet  ──┐
Spoke VPC/VNet  ──┼──>  Transit Hub  ──> Egress firewall ──> Internet
Spoke VPC/VNet  ──┘                  └──> Direct Connect / ExpressRoute / Interconnect
```
Plan non-overlapping CIDRs. Separate prod/non-prod hubs if blast radius matters.

### 5. Guardrails (preventive + detective)
- **Preventive (SCP / Azure Policy deny / Org Policy):** deny region-out-of-scope, deny public S3/Blob/GCS, deny root-key creation, deny disabling logging.
- **Detective:** Config rules / Defender / SCC findings → centralized Security account.
- **Cost:** budgets per OU with auto-notifications; SCP halts non-prod above hard cap.

### 6. Centralized logging
All accounts forward CloudTrail / Activity Log / Audit Logs and VPC flow logs to the Security account. Immutable storage (Object Lock / immutability policy / Bucket Lock) for compliance retention.

### 7. Codify everything
```hcl
# Terraform: bare minimum baseline module (AWS LZA-style)
module "account_baseline" {
  source = "./modules/account-baseline"

  account_id      = aws_organizations_account.this.id
  ou              = "Workloads/NonProd"
  vpc_cidr        = "10.42.0.0/16"
  hub_tgw_id      = data.aws_ssm_parameter.tgw_id.value
  log_archive_arn = data.aws_ssm_parameter.log_bucket.value
  default_tags = {
    cost-center = var.cost_center
    owner       = var.owner_email
    env         = var.env
  }
}
```

### 8. Operate as a product
- SLA on account vending (e.g., < 1 business day).
- Internal docs site with self-serve runbooks.
- Quarterly drift report; remediate via PR, not console.
- Versioned baseline; tenants opt into upgrades on a schedule.

## Common Pitfalls

| Pitfall | Why it bites | Fix |
| --- | --- | --- |
| Deep OU/MG hierarchies | Policies become unpredictable | Keep ≤ 3 levels |
| One account per team | Misses workload blast-radius separation | Account = workload + env, not team |
| Manual account creation | Drift, missing baselines | Mandatory factory pipeline |
| Wide-open default networking | Cross-environment lateral movement | Default-deny, explicit hub attachments |
| Local IAM users | Credential sprawl, bad audit trail | Federated SSO only |
| Logs in each account | Tampering, fragmented investigations | Centralized, immutable, retained per policy |
| Baseline never updated | Old accounts diverge from new | Versioned baseline + scheduled rollout |

## Output Format
1. OU/MG/Folder diagram.
2. Account/subscription/project naming convention.
3. Network topology diagram with CIDR plan.
4. Identity model (IdP, permission sets, break-glass).
5. Guardrail catalog (preventive + detective) mapped to compliance controls.
6. Logging architecture with retention.
7. IaC repo layout + factory pipeline description.
8. Operating model: who owns what, vending SLA, upgrade cadence.

## Abort Criteria
- No identity provider decision — block; everything depends on it.
- Compliance scope undefined — engage `../../security/compliance-governance/SKILL.md`.
- Org refuses central platform team — landing zones require a steward.

## Related Skills
- `../cloud-solution-architect/SKILL.md`
- `../finops/SKILL.md` — budgets, tag enforcement
- `../../security/infrastructure-security/` — network controls, key management
- `../../security/compliance-governance/` — control mapping

## Authoritative References
- AWS — Landing Zone Accelerator on AWS, Control Tower, Organizations best practices
- Microsoft — Cloud Adoption Framework, Azure Landing Zones (ALZ) reference implementations
- Google Cloud — Cloud Foundation Toolkit, Security Foundations Blueprint, Cloud Foundation Fabric
- CIS Foundations Benchmarks (AWS / Azure / GCP)
- NIST SP 800-207 (Zero Trust Architecture)

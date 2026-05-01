---
name: cloud-migration
description: Plan and execute cloud migrations using the 7Rs framework (Retain, Retire, Relocate, Rehost, Replatform, Repurchase, Refactor) with portfolio assessment, wave planning, and cutover patterns. Use when moving workloads from on-prem or one cloud to another, or when an existing migration has stalled.
---

# Cloud Migration

Most failed migrations failed at portfolio assessment, not at the cutover. The right answer for two-thirds of the portfolio is usually "retire" or "rehost-then-iterate"; the costly answer is "refactor everything first". Sequence by business value and dependency, not by technical curiosity.

## Stack Baseline (2026)

| Concern | AWS | Azure | GCP |
| --- | --- | --- | --- |
| Migration program | AWS Migration Hub, Migration Acceleration Program (MAP) | Azure Migrate, Cloud Adoption Framework | Google Cloud Migration Center, Rapid Migration Program |
| Discovery / dependency | AWS Application Discovery Service, Migration Evaluator | Azure Migrate Discovery & Assessment | Migration Center fit assessment, StratoZone |
| Server replication | AWS Application Migration Service (MGN) | Azure Migrate Server Migration / ASR | Migrate to Virtual Machines (m4ce) |
| DB migration | DMS + SCT | Azure Database Migration Service | Database Migration Service |
| Data transfer (bulk) | DataSync, Snow family, S3 Transfer Acceleration | Azure Data Box, AzCopy | Transfer Appliance, Storage Transfer Service |
| Containerization | App2Container, Porter | Azure Migrate App Containerization, Draft | Migrate to Containers (m4a) |
| Landing zone | LZA, Control Tower | ALZ | Cloud Foundation |
| IaC | Terraform / OpenTofu, CDK | Bicep, Terraform | Terraform |
| Cutover orchestration | MGN cutover, Route 53 weighted | ASR planned failover, Front Door | m4ce cutover, Cloud Load Balancing |

## When to Use
- Datacenter exit / lease expiry forcing a date.
- Multi-cloud rationalization or cloud-to-cloud move.
- M&A integration where one estate must absorb another.
- Modernization initiative blocked by legacy infra.
- Existing migration is stalled or over budget.

## Don't Use When
- Single greenfield service — use `../cloud-solution-architect/SKILL.md` directly.
- Pure refactor of an already-cloud workload — that is modernization, not migration.

## Prerequisites
- Executive sponsor + funded migration program (not a side project).
- Landing zone in target cloud (`../landing-zones/SKILL.md`) — at least the foundation.
- Identity federation to target cloud configured.
- Network connectivity (Direct Connect / ExpressRoute / Interconnect / VPN) sized.

## Inputs the Agent Should Gather
- Source estate inventory (servers, DBs, apps, dependencies).
- Business criticality and ownership per application.
- Hard dates (lease end, contract end, regulatory deadline).
- Compliance scope (data residency, sovereignty, encryption).
- Total budget envelope and run-cost expectation.
- Current operations team skill profile.

## Instructions

### 1. Run portfolio assessment before any move
Discover, classify, and decide an R per workload before sequencing. Without this, you will move zombies and break dependencies.

```
Application → criticality → fit-for-cloud → strategic value → R decision
```

| R | Definition | When to choose | Effort |
| --- | --- | --- | --- |
| **Retire** | Decommission | No business value, low/no usage | Lowest |
| **Retain** | Keep on-prem (for now) | Mainframe, hardware-bound, tactical reasons | Low |
| **Relocate** | Move VMware estate to cloud-native VMware (e.g., VMC, AVS, GCVE) | Tight datacenter exit, no app changes possible | Low |
| **Rehost** ("lift & shift") | Move VM-as-VM to cloud | Speed > optimization; iterate later | Low |
| **Replatform** ("lift & reshape") | Minor changes (e.g., self-managed DB → managed) | Capture cloud benefits without rewrite | Medium |
| **Repurchase** | Replace with SaaS | Commodity capability (CRM, email, ITSM) | Medium |
| **Refactor / Re-architect** | Significant rewrite for cloud-native | High strategic value, current arch is the bottleneck | High |

Default to **Rehost** for low-strategic apps under deadline pressure; **Refactor** only where the business case is explicit.

### 2. Build dependency-aware migration waves
- Group apps by shared dependencies (DB, auth, integrations).
- A wave moves together so cross-wave traffic isn't a hairball.
- Sequence by:
  1. Easy wins to prove the path (low criticality, low complexity).
  2. Highly coupled groups together.
  3. Critical workloads after the team has reps.
- Wave size: typically 5–25 apps; 6–10 weeks per wave end-to-end.

### 3. Establish the migration factory
- Standard runbook per R per workload archetype.
- Reusable IaC modules: VPC, subnets, IAM roles, monitoring, backup, tags.
- Automated cutover scripts (DNS swap, traffic weighting, validation).
- Rollback plan for each cutover, tested in staging.
- One status dashboard: discovered → assessed → designed → built → tested → cut-over → optimized.

### 4. Move the data deliberately
- **Small (< TB):** online transfer (DataSync / AzCopy / gsutil) over private link.
- **Medium (TB – 10s TB):** Snowball Edge / Data Box / Transfer Appliance for initial seed + delta sync.
- **Large (100s TB+):** physical transfer + ongoing replication; cutover when delta is minutes.
- Always validate checksums + row counts before traffic flips.

### 5. Cut over with a reversible plan
```
T-7d:  Final dependency review, comms to stakeholders.
T-2d:  Freeze schema/config changes upstream.
T-1d:  Final data sync test; validate counts.
T-0  : Cutover window
        - Stop writes on source (or dual-write window).
        - Final delta sync.
        - Validate target.
        - Flip DNS / weighted routing 0→100% over N minutes.
        - Smoke tests + business validation.
        - Decision point: proceed or rollback (criteria written in advance).
T+24h: Observe; keep source warm for rollback window (typically 7–30 days).
T+30d: Decommission source per retention rules.
```

### 6. Don't carry on-prem patterns into the cloud
After rehost, schedule the optimization wave: right-size, replace self-managed services with managed equivalents, adopt autoscaling, refactor hot code paths. The business case usually requires it; budget for it explicitly.

### 7. Track the metrics that matter
- Apps migrated per wave vs plan.
- Run cost vs steady-state target (watch for rehost premium until optimized).
- Incidents per migrated app, first 30 / 60 / 90 days.
- Time from discovered → cut-over per archetype (the factory's flow metric).
- Data egress during dual-run period.

## Common Pitfalls

| Pitfall | Why it bites | Fix |
| --- | --- | --- |
| Skipping discovery to "save time" | Move zombies, break unknown deps | Run dependency mapping before any wave |
| Refactor everything first | Years of cost before any benefit | Rehost first, refactor where ROI exists |
| One mega-wave at the end | Concentrated risk, missed deadlines | Many small waves with feedback |
| Underestimating data egress / sync windows | Cutover misses window, rolled back | Bench transfer rate; physical when needed |
| Lift-and-shift then walk away | Cloud bill is higher than on-prem forever | Mandatory optimization wave per workload |
| Cutover with no rollback plan | First failure is unrecoverable | Pre-written rollback + warm source |
| Ignoring identity & network until cutover | Apps work, users can't auth | Identity / network in pre-req wave 0 |
| One team owning everything | Bottleneck; no skill transfer | Factory + paired squads with workload owners |
| Treating retire as harder than move | Avoidable cost to migrate trash | Aggressive retire/repurchase pass first |

## Output Format
1. Portfolio assessment: each app → R + rationale + criticality.
2. Wave plan with dependencies and dates.
3. Landing zone gap list (must close before wave 1).
4. Factory runbooks per archetype (web, batch, DB, file).
5. Data transfer plan with method, size, and cutover delta.
6. Cutover and rollback playbook per workload.
7. Cost model: migration spend, steady-state target, optimization roadmap.
8. Risk register with owners and mitigations.

## Abort Criteria
- No executive sponsor or funding — escalate; migration without sponsorship dies in wave 2.
- Hard date with insufficient capacity — replan scope (more retire/relocate, fewer refactor).
- Discovery shows critical undocumented dependency (e.g., licensed mainframe call-out) — pause, redesign that wave.

## Related Skills
- `../cloud-solution-architect/SKILL.md` — target architecture per workload
- `../landing-zones/SKILL.md` — must exist before wave 1
- `../disaster-recovery/SKILL.md` — preserve continuity during dual-run
- `../finops/SKILL.md` — budget guardrails, optimization wave
- `../../security/compliance-governance/` — control mapping during transition
- `../../tech-lead/cross-functional-leadership/` — program coordination

## Authoritative References
- AWS — Migration Acceleration Program, AWS Prescriptive Guidance for Migration, MGN docs
- Microsoft — Cloud Adoption Framework (Migrate methodology), Azure Migrate docs
- Google Cloud — Migration Center, Rapid Migration Program, Architecture Framework migration guides
- Gartner — 7 Rs of cloud migration (origin: 5 Rs by Stephen Orban / AWS, extended)
- TOGAF — migration planning techniques
- ISO/IEC 27017 — cloud-specific control set

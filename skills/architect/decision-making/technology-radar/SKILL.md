---
name: technology-radar
description: Build and maintain an internal technology radar with Adopt / Trial / Assess / Hold rings, adapting the ThoughtWorks methodology to your context. Use to govern technology choices across teams without central command-and-control.
---

# Internal Technology Radar

A technology radar steers an engineering organization without dictating choices. It captures a point-in-time opinion - what to use confidently, what to try, what to evaluate, what to retire - so teams make consistent decisions without waiting on a committee. Run it as a quarterly cadence with transparent evidence.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Methodology | ThoughtWorks Radar Vol 31 (2026) format, internalized |
| Rings | Adopt, Trial, Assess, Hold |
| Quadrants | Techniques, Tools, Platforms, Languages & Frameworks |
| Tooling | `thoughtworks/build-your-own-radar` (OSS) or AOE Radar |
| Cadence | Quarterly publication; rolling intake |
| Governance | Radar council (rotating, cross-Topology) |

## When to Use
- Standing up architectural governance across multiple teams.
- Reducing tech sprawl after M&A or rapid growth.
- Communicating direction to engineers, hiring, and procurement.
- Capturing lessons from POCs and incidents in a durable form.

## Prerequisites
- Radar council with representatives from Stream-Aligned, Platform, and Enabling teams.
- Intake process (PR or form) with required evidence per blip.
- Public publishing surface (internal site, Backstage plugin).
- Definition of each ring agreed in writing (see below).

## Instructions

```mermaid
flowchart LR
  A[Intake: blip proposal + evidence] --> B[Triage by quadrant]
  B --> C[Council debate]
  C --> D{Ring decision}
  D --> E[Adopt]
  D --> F[Trial]
  D --> G[Assess]
  D --> H[Hold]
  E --> I[Publish radar]
  F --> I
  G --> I
  H --> I
  I --> J[Quarterly review + movement]
```

1. **Define your rings.** Adopt = default for new work; Trial = use in pilot teams with monitoring; Assess = worth a POC; Hold = do not start new work, plan exit.
2. **Open intake.** Anyone can propose a blip via PR with: name, quadrant, ring suggestion, evidence (POC, incident, vendor due diligence), proposed owner.
3. **Triage by quadrant.** Council assigns a reviewer per blip; reviewer summarizes evidence and counter-evidence in 1 page.
4. **Debate and decide.** Council meets monthly; uses Cynefin to scope risk and `build-vs-buy` outputs as input. Decision needs simple majority + no veto from Security or SRE leads.
5. **Record movement explicitly.** Each blip carries a history (e.g., Assess Q1 -> Trial Q2 -> Adopt Q3) and the ADRs that triggered the move.
6. **Publish quarterly.** Generate the radar from a CSV or YAML source of truth; commit to repo; auto-deploy to internal site.
7. **Enforce Hold with intent.** Pair every Hold with a migration owner and a target retirement date; track in `migration-strategy`.
8. **Review usage.** Sample real repos via SBOM/dependency scanning; flag drift between radar and reality.

### Blip Source Format (YAML)

```yaml
- name: OpenTelemetry
  quadrant: tools
  ring: adopt
  isNew: false
  description: |
    Default observability instrumentation across all new services.
    Replaces Jaeger and ad-hoc StatsD agents.
  evidence:
    - adr: ADR-0117
    - incident: INC-2025-0421 (resolved by OTel traces)
  owner: platform-observability
  history:
    - { quarter: 2025-Q2, ring: trial }
    - { quarter: 2025-Q4, ring: adopt }

- name: Self-hosted vector database
  quadrant: platforms
  ring: hold
  isNew: true
  description: Prefer managed alternatives; ops cost outweighs benefit at our scale.
  owner: data-platform
```

### Ring Definitions (publish these)

```markdown
- Adopt: Proven at our scale. Default choice; deviation requires an ADR.
- Trial: Worth investing in. Use in pilot teams with explicit monitoring + readout.
- Assess: Promising. POC only; not for production without moving to Trial.
- Hold: Do not start new work. Existing usage has a documented exit plan.
```

## Common Pitfalls
| Pitfall | Symptom | Mitigation |
| --- | --- | --- |
| Radar as mandate | Teams bypass governance | Frame as guidance; require ADR for deviation, not approval |
| No evidence in intake | Opinion-driven blips | Require POC, incident, or vendor doc per blip |
| Stale radar | Teams ignore it | Quarterly cadence + auto-publish from source |
| Hold without exit plan | Legacy lingers forever | Pair Hold with owner + retirement date |
| Council bottleneck | Slow decisions, shadow IT | Rolling intake + monthly meeting; default to "Assess" if undecided |

## Output Format
- `radar/blips.yaml` source of truth in repo.
- Generated radar site (HTML) published per quarter with changelog.
- Each blip links to ADRs, POC readouts, and owner.
- Drift report comparing radar against SBOM/dependency scans.

## Authoritative References
- ThoughtWorks Technology Radar Vol 31 (2026) - https://www.thoughtworks.com/radar
- ThoughtWorks, "Build Your Own Radar" - https://github.com/thoughtworks/build-your-own-radar
- Team Topologies, Skelton & Pais - Enabling team patterns
- AOE Technology Radar (OSS alternative) - https://github.com/AOEpeople/aoe-technology-radar
- Dan McKinley, "Choose Boring Technology" (informs Adopt criteria)

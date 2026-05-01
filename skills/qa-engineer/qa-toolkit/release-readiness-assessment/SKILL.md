---
name: release-readiness-assessment
description: Run a release readiness assessment — functional, perf, security, a11y, observability, rollback, comms — producing a Go/No-Go with documented residual risks. Use before any production release.
source: self
date_added: 2026-05-01
---

# Release Readiness Assessment

A readiness assessment is a **decision**, not a status update. The output is Go / No-Go / Go-with-Conditions, recorded with the residual risks accepted by name.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Format | 30–45 min checklist review with eng lead, QA lead, SRE, PM, security on-call |
| Source of truth | Release ticket linked to artifacts (test runs, perf, sec scans, a11y, dashboards) |
| Gate stages | Pre-deploy → Canary → Full rollout |
| Rollback | Deterministic, tested, time-boxed; feature flags for soft-rollback |
| Comms | Pre-release notice, status page template, customer comms drafted |

## When to Use

- Every production release that changes behavior, schema, or dependencies.
- Major version bumps; framework or runtime upgrades.
- High-risk changes (auth, billing, data migration).
- Post-incident re-deploy.

## Checklist (paste-ready)

```
## Release: orders-api v3.14.0 — 2026-05-04 09:00 UTC
Owner: @rel-mgr   Tech lead: @tl-orders   QA lead: @qa-lead   SRE: @sre-oncall

### 1. Scope & changes
- [ ] Release notes drafted; user-visible changes listed
- [ ] Migration plan (DB, schema, infra) attached
- [ ] Feature flag plan (default off; roll-out steps)

### 2. Functional quality
- [ ] All PRs in scope green on main
- [ ] Smoke + critical regression suites green on staging
- [ ] Acceptance criteria mapped to tests; coverage 100% of in-scope ACs
- [ ] No open S1; ≤ 2 open S2 (each with mitigation)

### 3. Non-functional
- [ ] Perf baseline diff within budget (p99 +≤ 5%, error +≤ 0.05%)
- [ ] Soak (24h) passed for tier-1 services if behavior changed
- [ ] Security: SCA, SAST, secrets scan, container scan — no Critical/High
- [ ] Threat model updated if surface changed
- [ ] Accessibility: axe critical/serious = 0 on impacted surfaces
- [ ] Privacy: PII handling reviewed; data flow diagram current

### 4. Observability
- [ ] New SLOs / dashboards in place
- [ ] Alerts wired (Sev 1/2/3 routing) and tested
- [ ] Trace coverage on changed paths
- [ ] Log volume budget respected; sampling configured

### 5. Operability
- [ ] Runbook updated for new failure modes
- [ ] On-call briefed; pager schedule confirmed
- [ ] Capacity headroom ≥ 30% at forecast peak
- [ ] Dependencies & rate limits checked (3rd-party quotas)

### 6. Rollback / recovery
- [ ] Rollback path documented and rehearsed
- [ ] DB migration is forward + backward compatible (or blue/green)
- [ ] Feature flags enable soft-rollback per cohort
- [ ] RTO ≤ <minutes>; RPO defined

### 7. Comms
- [ ] Internal: #releases channel notice scheduled
- [ ] External: status page draft (incident + maintenance template)
- [ ] Customer-facing changelog / docs PR ready
- [ ] Sales / Support enablement note shared

### 8. Compliance
- [ ] SOC 2 evidence captured (change ticket, approvals, tests, deploy log)
- [ ] Data residency unchanged (or change ADR linked)
- [ ] License & SBOM updated (CycloneDX / SPDX)

### Decision
[ ] Go
[ ] Go with conditions: <list>
[ ] No-Go: <blockers + ETA>

Residual risks accepted (by name):
  - <risk> → Owner: <name>  Mitigation: <plan>
```

## Canary & Roll-out Pattern

1. **Deploy to 1% (or single AZ / cohort)** for 30 min.
2. **Watch SLOs**: error rate, latency p99, business KPI (orders/min), per-canary diff.
3. **Auto-abort** if error rate > 1.5× baseline for 5 min.
4. **Promote in stages** (1% → 10% → 50% → 100%) with health checks between.
5. **Bake time** before full rollout (≥ 15 min for critical services).

## Decision Outputs

- **Go**: all gates green; risks listed and acknowledged.
- **Go with Conditions**: explicit conditions ("flag stays off in EU until X") with owner.
- **No-Go**: blockers listed with ETA and re-readiness date.

The decision is recorded on the release ticket and signed by eng + QA + SRE leads.

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Status-update meeting with no decision | Demand Go / No-Go / Conditions outcome |
| Flag everything "on" Day 1 | Stage flags; soft-rollback path matters |
| Rollback "in theory" | Rehearse in staging; time-box it |
| DB migrations one-way | Make migrations expand-then-contract; bidirectional safe |
| No SLO bake-in | Auto-abort on SLO breach during canary |
| Missing comms | Status page + Sales note + Support runbook before go |
| Compliance evidence collected after | Capture during; not retro-evidence |
| Tier-1 release on Friday afternoon | Forbid by default; explicit exec approval to override |

## Output Format

```
Release: orders-api v3.14.0
Decision: GO with conditions
Conditions:
  - EU rollout deferred 24h pending tax-svc quota raise (Owner: @ops, ETA 2026-05-05)
Residual risks accepted:
  - Cache eviction may climb after 12h — monitor; pre-baked dashboard alert
Window: 2026-05-04 09:00–10:30 UTC
Canary: 1% → 10% → 50% → 100% with 15m bake each
Owners on call: @sre-oncall (SRE), @rel-mgr (lead)
Rollback: feature flag fast-checkout off + redeploy v3.13.2 in ≤ 8m
```

## References

- Google SRE Book — Release engineering chapters
- DORA — Change-failure rate, MTTR
- AWS Well-Architected — Operational excellence
- Microsoft Azure — Safe deployment practices
- *Accelerate* — Forsgren/Humble/Kim

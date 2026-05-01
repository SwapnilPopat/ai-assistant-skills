---
name: quality-gate-design
description: Design quality gates across PR, merge, deploy, and release with pass/fail thresholds, escape valves, and audit. Use when standardizing engineering excellence or shipping faster without dropping the floor.
source: self
date_added: 2026-05-01
---

# Quality Gate Design

A quality gate is a binary decision at a specific point in the lifecycle. Good gates are **automated, fast, and meaningful**: false positives erode trust; false negatives erode quality. This skill defines the gates, thresholds, and overrides that scale.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| CI | GitHub Actions, GitLab CI, Buildkite, Jenkins; required status checks |
| Code | ESLint/Biome, ruff, golangci-lint, ktlint, SonarQube/Sonar Cloud, Semgrep, CodeQL |
| Tests | Vitest/JUnit/pytest, Pact, Stryker/PIT, Playwright |
| Security | SCA (Snyk/Dependabot/OSV), SAST (CodeQL/Semgrep), secrets (gitleaks), container (Trivy) |
| Perf | k6 baseline diff (per skill `performance-baseline`) |
| Accessibility | axe-core in CI, Lighthouse CI |
| Release | Argo Rollouts / Flagger; canary metrics auto-abort |
| Audit | Required status checks list locked by branch protection |

## When to Use

- New repo / monorepo standardization.
- Recurring defect classes leaking despite tests.
- Compliance (SOC 2, ISO 27001, ISO 25010) evidence required.
- Reducing change-failure rate (DORA).

## Gate Map

```
PR opened → Pre-merge → Merge to main → Pre-deploy → Canary → Full rollout
   │           │              │              │          │           │
   ▼           ▼              ▼              ▼          ▼           ▼
 lint+   unit+component+   build+SBOM+   integration+  SLO        post-deploy
 secret  contract+a11x+    sign+image+   smoke+perf    auto-      synthetic +
 scan+   unit-coverage     scan          baseline      abort      drift checks
 type
```

## Per-Gate Thresholds (template)

### PR open (sub-2-min feedback)

| Check | Pass condition |
| --- | --- |
| Type check | 0 errors |
| Lint (Biome/ESLint) | 0 errors |
| Secrets scan (gitleaks) | 0 findings |
| Unit tests (changed files & deps) | 100% pass |
| Coverage on touched files | ≥ 80% line, ≥ 75% branch |

### Pre-merge (sub-15-min)

| Check | Pass condition |
| --- | --- |
| Full unit + component | 100% pass; flake re-runs ≤ 1 |
| Contract tests (Pact/Schemathesis) | 100% pass; consumer verification |
| Mutation tests (critical libs) | ≥ 80% mutation score |
| SCA / Dependabot | 0 Critical/High; ≤ N Medium; license allowlist clean |
| SAST (CodeQL/Semgrep) | 0 new Critical/High |
| Accessibility (axe per story/page) | 0 critical/serious |
| API/UI E2E smoke | 100% pass |
| Code coverage diff | no decrease > 2 pts |

### Pre-deploy (post-merge to main, ≤ 30 min)

| Check | Pass condition |
| --- | --- |
| Build reproducible | hash matches |
| SBOM generated (CycloneDX/SPDX) | yes |
| Image scan (Trivy) | 0 Critical/High |
| Image signed (Cosign) | yes |
| IaC plan + policy (OPA/Conftest) | no high-risk changes |
| Migration safety check | forward+backward compatible |

### Canary (5–30 min)

| Check | Pass condition |
| --- | --- |
| Error rate diff vs. baseline | ≤ +0.05% absolute |
| Latency p99 diff | ≤ +5% |
| Saturation (CPU, mem) | within budget |
| Business KPI (orders/min, signups/min) | within ±5% expected |
| Auto-abort if any red sustained > 3 min | yes |

### Release / post-deploy

| Check | Pass condition |
| --- | --- |
| Synthetic monitors green | yes |
| Drift check (config vs. expected) | no drift |
| Comms posted | yes |

## Design Rules

1. **Gates must be fast at their phase** — slow gates push later or get bypassed.
2. **Every gate has an owner** and an SLA for fixing breakages.
3. **Escape valve is explicit and audited** — no `--no-verify` culture; instead, a documented `release-exception` label requiring named approver, expiry, and ticket.
4. **No gate without action** — if the team always overrides, fix the gate or delete it.
5. **Gates are versioned** with the repo (config-as-code).
6. **Diff-only on PR; full on main** — keep PR feedback under 15 min.

## CI Snippet (essence)

```yaml
# .github/workflows/ci.yml
on: [pull_request]
jobs:
  fast:
    timeout-minutes: 5
    steps:
      - uses: actions/checkout@v4
      - run: npm ci
      - run: npx biome check .
      - run: npx vitest related --changed --run
  full:
    timeout-minutes: 15
    needs: fast
    steps:
      - run: npm test -- --reporter=junit
      - run: npx pact-broker can-i-deploy --pacticipant orders-api --version $GITHUB_SHA
      - run: npx stryker run --mutate "src/billing/**/*.ts"
      - run: npx playwright test --grep @smoke
      - uses: github/codeql-action/analyze@v3
      - uses: aquasecurity/trivy-action@master
        with: { scan-type: fs, severity: 'CRITICAL,HIGH', exit-code: '1' }
```

## Branch Protection

```jsonc
// repo settings (essence)
{
  "required_status_checks": ["fast","full","sast","contract","a11y"],
  "required_pull_request_reviews": { "required_approving_review_count": 1, "require_code_owner_reviews": true },
  "enforce_admins": true,
  "restrictions": null
}
```

## Override (escape valve)

```yaml
# release-exception template (issue)
title: "Release exception: <reason>"
body: |
  Service:        orders-api
  Gate skipped:   contract-tests
  Reason:         consumer not yet upgraded; coordinated rollback ready
  Approver:       @engineering-director
  Expires:        2026-05-08T17:00Z (auto-revoke)
  Compensating:   manual contract verification + canary at 1% for 1h
```

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Slow PR gates → engineers bypass | Move heavy checks to `full` job; keep PR < 15 min |
| Flaky gates → trust collapse | Auto-quarantine; flake budget; weekly review |
| Override has no audit | Mandatory issue + named approver + expiry |
| Gate without owner | Refuse to merge; assign owner |
| Coverage as the only gate | Pair with mutation + contract + a11y + perf |
| Gate measures wrong thing | Tie threshold to outcome (escaped defect class) |
| No canary auto-abort | Argo Rollouts / Flagger with metric analysis |
| All-or-nothing release | Stage canary; soft-rollback via flag |

## Output Format

```
Gate: pre-merge / orders-api
Required: type ✅ | lint ✅ | unit ✅ | component ✅ | contract ✅ | a11y ✅ | mutation ⚠ (78%, target 80%)
Override: not applied
Owner: @platform   SLA: fix breakages ≤ 1 day
Recent flake: 0 in 50 runs
```

## References

- DORA — Change-failure rate, deployment metrics
- Google — *Continuous Integration at Google*
- M. Fowler — *Continuous Integration*: <https://martinfowler.com/articles/continuousIntegration.html>
- Argo Rollouts metric analysis: <https://argo-rollouts.readthedocs.io/en/stable/features/analysis/>
- *Continuous Delivery* — Humble & Farley
- Sigstore / Cosign for image signing

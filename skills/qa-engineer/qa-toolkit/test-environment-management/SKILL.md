---
name: test-environment-management
description: Provision and govern test environments — local, ephemeral PR previews, staging, perf, prod-canary — with parity, data, secrets, and refresh policy. Use when environments are flaky, drift from prod, or block testing.
source: self
date_added: 2026-05-01
---

# Test Environment Management

Environments are infrastructure with a job: produce trustworthy signal. This skill covers how to size, isolate, refresh, and govern them so tests aren't gated by "is staging up?".

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Local | docker-compose / Tilt / DevContainers + Testcontainers per language |
| Ephemeral PR | Argo CD ApplicationSet + Helm; or Vercel/Netlify previews + Neon/Supabase branches |
| Staging | Permanent, prod-shaped (same regions, AZs, replica spec scaled) |
| Perf | Isolated; replica spec matches prod; pinned for repeatability |
| Prod-canary | 1% slice; same code path; real traffic |
| IaC | Terraform 1.10 / OpenTofu, Pulumi 4, Crossplane 2 |
| Secrets | External Secrets Operator + AWS/GCP/Azure Secret Manager / HashiCorp Vault |
| Data | Synthetic + masked snapshots from prod via tools like Tonic.ai, Snaplet, Neosync |

## When to Use

- Tests fail because "staging is broken".
- Engineers can't reproduce bugs locally.
- PRs sit because there's only one shared staging.
- Schema changes flake against an ancient seed dataset.
- Security/compliance requires PII-free non-prod data.

## The Five-Tier Environment Model

| Tier | Purpose | Lifetime | Data | Parity vs. prod |
| --- | --- | --- | --- | --- |
| Local | Fast inner loop | dev session | Faker / Testcontainers | low (1× replica) |
| Ephemeral PR | Per-PR validation | until PR merge | seeded fixtures | medium (1× replica, real services) |
| Staging | Pre-merge integration + UAT | permanent | refreshed weekly from masked prod | high (same shape, ½ scale) |
| Perf | SLO validation | permanent | synthetic with prod cardinality | high (same instance type, scaled) |
| Prod-canary | Real-traffic validation | always | prod | exact |

## Provisioning Patterns

### Ephemeral PR previews (k8s + Argo)

```yaml
# argocd ApplicationSet excerpt
generators:
  - pullRequest:
      github: { owner: acme, repo: shop, labels: [preview] }
template:
  metadata: { name: 'shop-pr-{{number}}' }
  spec:
    source:
      repoURL: https://github.com/acme/shop
      targetRevision: '{{head_sha}}'
      path: deploy/helm
      helm:
        parameters:
          - { name: image.tag, value: 'pr-{{number}}' }
          - { name: ingress.host, value: 'pr-{{number}}.preview.shop.dev' }
    destination: { server: https://kubernetes.default.svc, namespace: 'pr-{{number}}' }
    syncPolicy: { automated: { prune: true, selfHeal: true } }
```

### Database branching (Neon / Supabase / Postgres branchable)

```bash
# Neon CLI in CI
neon branch create --project-id <id> --name "pr-${PR_NUM}" --parent main
export PG_URL=$(neon connection-string --project-id <id> --branch "pr-${PR_NUM}")
```

### Seeded test data builders (per-tier)

```ts
// tooling/seed/seed.ts
export async function seedShop(api: Client, opts: { tier: 'local'|'pr'|'staging' }) {
  await api.users.create({ email: 'bot@acme.test', role: 'std-merchant' });
  for (let i = 0; i < (opts.tier === 'staging' ? 5_000 : 50); i++) {
    await api.products.create({ sku: `SKU-${i}`, price: 1_000 + i });
  }
}
```

## Data Hygiene

- **Never copy raw prod data to non-prod**. Use masked snapshots (Tonic, Snaplet, Neosync, Pgmask) — automated, audited.
- **Refresh staging weekly** (snapshot → mask → restore); keep n−1 snapshot for rollback.
- **PII columns rules in IaC** (which fields to mask/redact); CI fails on new column without rule.
- **Synthetic data factories** for perf — match prod cardinality (5M users, 100M orders) without copying prod.

## Secrets

- Per-env Secret Manager namespace; ESO syncs to k8s.
- No secrets in git, ever (gitleaks pre-commit + CI).
- Rotate bot credentials monthly; tests pull from a stable name, not a hard-coded value.
- Per-PR previews get short-TTL credentials.

## Governance

- **Owner per environment** in CODEOWNERS / Backstage; escalation path published.
- **Status page** for non-prod (yes — engineers are "customers").
- **Refresh schedule** documented; deviations announced.
- **Cleanup job** removes idle namespaces > 14 days; PR previews die with PR close.
- **Drift detection** (Terraform plan in CI; ArgoCD OutOfSync alerts).

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| One shared staging for everything | Add ephemeral PR previews; reserve staging for integration |
| "Works on my machine" — diverged local | Use Testcontainers + DevContainers; pin versions |
| Stale staging data hides bugs | Weekly mask-and-restore; track refresh recency |
| Real PII in non-prod | Mask via tooling; CI gate on new PII columns |
| Secrets in repo | gitleaks + ESO + Vault |
| No cleanup of PR namespaces | TTL job; default destroy on PR close |
| Perf env autoscaling on | Pin replicas; otherwise tests are noise |
| Drift between IaC and live | Plan-on-PR; alert on OutOfSync |
| Engineers can't access logs/traces | Same observability surfaces as prod (read-only) |

## Output Format (env health page)

```
Environments — health (auto-refreshed 2026-05-01T14:00Z)
  local       — green   docker-compose v3 (last update 2026-04-29)
  PR previews — 14 active, 2 stuck (cleanup in 24h)  Avg create 4m12s
  staging     — green   data refreshed 2026-04-29 (T-2d)  ✅
  perf        — green   pinned 12 replicas; baseline drift +1.2%
  prod-canary — 1% slice healthy; aborted 0 / last 30 deploys
Owners: @sre-platform (PR/staging), @perf-guild (perf)
```

## References

- Argo CD ApplicationSets (PR generator): <https://argo-cd.readthedocs.io/en/stable/operator-manual/applicationset/>
- Crossplane / Pulumi / Terraform docs
- Neon database branching: <https://neon.tech/docs/introduction/branching>
- Tonic.ai / Snaplet / Neosync (data masking)
- External Secrets Operator: <https://external-secrets.io/>
- Google SRE Workbook — *Managing Load*

---
name: multi-tenant-architecture
description: Design tenant isolation, data partitioning, and noisy-neighbor controls for SaaS platforms. Use when building or evolving a system that serves multiple customers from shared infrastructure.
---

# Multi-Tenant Architecture

Choose isolation models per layer (compute, data, identity, network) so each tenant gets the right blend of cost, blast-radius, and compliance. Multi-tenancy is a deliberate spectrum from full pool to dedicated silo, not a single switch.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Data isolation | Postgres 17 Row-Level Security (RLS) for pool; schema-per-tenant for bridge; database-per-tenant for silo |
| Compute isolation | Kubernetes namespaces + Kyverno / OPA Gatekeeper policies; vCluster or Karpenter node pools for silo tenants |
| Identity | OIDC with tenant claim; Auth0, Entra ID External ID, or Keycloak 25; SCIM 2.0 for provisioning |
| Networking | Istio ambient mesh with AuthorizationPolicy per tenant; Cilium network policies; per-tenant egress |
| Provisioning | Crossplane or Terraform 1.9 with tenant modules; Backstage 1.30+ for self-service onboarding |
| Observability | OpenTelemetry with `tenant.id` resource attribute; per-tenant SLO dashboards (Grafana, Honeycomb) |
| Quotas / limits | Kubernetes ResourceQuota, KEDA autoscaling, gateway-level token-bucket per tenant |
| Compliance | SOC 2, ISO/IEC 27001:2022, GDPR; data residency via regional deployments |

## When to Use
- Launching a SaaS product or moving from single-tenant installs to a shared platform.
- A pooled tenant has outgrown shared limits and needs a silo or bridge model.
- Regulatory or enterprise customers demand isolation, residency, or BYOK.
- Investigating a noisy-neighbor or cross-tenant data exposure incident.

## Prerequisites
- Tenant taxonomy: free, pro, enterprise, regulated; expected count and size distribution.
- Compliance requirements (SOC 2, HIPAA, GDPR, data residency) per tier.
- Identity provider strategy and tenant-to-user mapping rules.
- Cost model and target gross margin per tenant tier.

## Instructions

1. **Pick an isolation model per layer**: Decide independently for compute, data, network, and identity. Most platforms land on pool by default with silo overrides for top tiers.

   ```mermaid
   flowchart TB
       subgraph Pool[Pool - shared everything]
         P1[App pods] --> PDB[(Shared DB w/ RLS)]
       end
       subgraph Bridge[Bridge - shared compute, isolated data]
         B1[App pods] --> BDB1[(Schema tenant_a)]
         B1 --> BDB2[(Schema tenant_b)]
       end
       subgraph Silo[Silo - dedicated stack]
         S1[Namespace tenant_x] --> SDB[(DB tenant_x)]
       end
   ```

2. **Enforce data isolation in code and DB**: For pool, set a tenant context on every connection and rely on RLS as a backstop, not the only check.

   ```sql
   ALTER TABLE invoice ENABLE ROW LEVEL SECURITY;
   CREATE POLICY tenant_isolation ON invoice
     USING (tenant_id = current_setting('app.tenant_id')::uuid);

   -- Per-request, before any query:
   SET LOCAL app.tenant_id = '...';
   ```

3. **Propagate tenant identity end-to-end**: Extract `tenant_id` from a signed JWT claim at the gateway, attach to request context, OTel baggage, log fields, and downstream calls. Never trust a tenant ID from a request body.

4. **Control noisy neighbors**: Apply quotas at every shared resource: gateway rate limits per tenant, DB connection pools per tenant, Kubernetes ResourceQuota and LimitRange, async queue concurrency caps, and per-tenant circuit breakers.

5. **Design tenant lifecycle**: Codify onboarding and offboarding as automation, not tickets.

   ```yaml
   # Crossplane Composition (excerpt)
   apiVersion: platform.acme.io/v1alpha1
   kind: Tenant
   metadata: { name: acme-corp }
   spec:
     tier: enterprise
     region: eu-central-1
     isolation: { compute: namespace, data: schema }
     dataResidency: EU
     features: [sso, audit-export, byok]
   ```

   Offboarding must guarantee deletion across DB, object storage, search indexes, backups (with retention windows), and logs, with a signed evidence record.

6. **Define per-tenant SLOs and metering**: Track availability, latency, and error rate per tenant, not just globally. Emit usage events for billing (requests, storage, seats) and reconcile daily.

7. **Plan migration paths between models**: Build a documented runbook to promote a tenant from pool to bridge to silo (and back) without downtime, including data export, cutover, and DNS/routing updates.

8. **Threat model cross-tenant risks**: Specifically test for IDOR, cache key collisions, log leakage, shared background jobs, and shared ML/embedding indexes. Add automated tests that run as tenant A and assert zero visibility into tenant B.

## Common Pitfalls

| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Tenant ID from request body | Trivial cross-tenant access via tampered payloads | Derive tenant ID only from verified token; reject mismatches |
| RLS without `SET LOCAL` discipline | Forgotten context leaks all tenants on one query | Wrap DB access in a tenant-aware session; add CI test that fails if RLS bypassed |
| Single shared cache keyed without tenant | Tenant A sees tenant B data from Redis | Prefix every cache key with `tenant_id`; assert in code review |
| Global background jobs | One tenant's batch starves others | Per-tenant queues or weighted fair scheduling; concurrency caps |
| No per-tenant observability | Cannot diagnose or bill noisy neighbors | Add `tenant.id` to all telemetry; build per-tenant dashboards |
| Silo sprawl | Cost and ops burden explodes | Reserve silos for top tier; automate via Crossplane; sunset unused silos |

## Output Format

Deliver a multi-tenancy design doc containing: tenant taxonomy and tier matrix, isolation choices per layer with rationale, data model with RLS / schema strategy, identity and tenant-context propagation, quota and SLO table per tier, onboarding/offboarding runbooks, threat model focused on cross-tenant risks, and a migration plan between isolation models.

## Authoritative References

- [AWS SaaS Lens - Well-Architected Framework](https://docs.aws.amazon.com/wellarchitected/latest/saas-lens/saas-lens.html)
- [Microsoft Azure Architecture Center - Multitenancy](https://learn.microsoft.com/azure/architecture/guide/multitenant/overview)
- [Google Cloud - Multi-tenant SaaS patterns](https://cloud.google.com/architecture/multi-tenant-saas)
- [PostgreSQL Row Security Policies](https://www.postgresql.org/docs/current/ddl-rowsecurity.html)
- [Kyverno policy engine](https://kyverno.io/docs/)
- [Crossplane documentation](https://docs.crossplane.io/)
- [ISO/IEC 27001:2022](https://www.iso.org/standard/27001)

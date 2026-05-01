---
name: api-gateway-design
description: Design API gateways and Backend-for-Frontend (BFF) layers with edge auth, rate limiting, and OpenAPI 3.1 contracts. Use when client-facing traffic must be routed, secured, shaped, and observed across many backend services.
---

# API Gateway Design

The gateway is the contract surface between clients and your services: it terminates TLS, authenticates callers, enforces quotas, routes by API version, and emits the telemetry that defines your public SLOs. Keep it thin, declarative, and versioned like code.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Gateway runtime | Envoy Gateway, Kong Gateway 3.7, AWS API Gateway / API Gateway v2, Azure API Management, Apigee X |
| Standard | Kubernetes Gateway API 1.2; OpenAPI 3.1; AsyncAPI 3.0 for event endpoints |
| AuthN/Z | OIDC / OAuth 2.1, JWT with JWKS, mTLS for partners, FAPI 2.0 for high-assurance |
| Rate limiting | Token bucket per `(tenant, route)`; Envoy global rate limit service; Redis-backed |
| WAF / bot | AWS WAF, Cloudflare WAF, Fastly Next-Gen WAF; OWASP CRS 4 |
| Schema enforcement | Request/response validation against OpenAPI; Spectral linting in CI |
| BFF | Per-channel BFFs (web, mobile, partner) with GraphQL or tRPC where it pays off |
| Observability | OTel HTTP semconv, RED metrics, access logs with `trace_id`, per-route SLOs |

## When to Use
- Multiple backends serve a single client surface and need uniform auth, quotas, and routing.
- Public APIs require versioning, deprecation, and contract enforcement.
- You need a single edge to apply WAF, bot management, and rate limiting.
- Different client classes (web, mobile, partner) need different shapes and SLAs.

## Prerequisites
- Service catalog with owners, SLOs, and per-route latency budgets.
- Identity provider and token format agreed across services.
- OpenAPI 3.1 specs for every backend route exposed.
- Telemetry pipeline able to ingest gateway metrics and logs at request scale.

## Instructions

1. **Decide gateway vs BFF (often both)**: Use a thin platform gateway for cross-cutting concerns (auth, quota, routing, WAF) and per-channel BFFs for client-shaped aggregation. Do not let one component own both forever.

   ```mermaid
   flowchart LR
     C1[Web] --> BFFW[Web BFF]
     C2[Mobile] --> BFFM[Mobile BFF]
     C3[Partner] --> GW[Edge Gateway]
     BFFW --> GW
     BFFM --> GW
     GW --> S1[Orders]
     GW --> S2[Catalog]
     GW --> S3[Identity]
   ```

2. **Treat OpenAPI 3.1 as the source of truth**: Generate routes, validation, SDKs, and docs from the spec. Lint with Spectral in CI; fail builds on breaking changes; publish a deprecation policy (e.g. min 6 months, `Deprecation` and `Sunset` headers).

3. **Express config as Gateway API**:

   ```yaml
   apiVersion: gateway.networking.k8s.io/v1
   kind: HTTPRoute
   metadata: { name: orders }
   spec:
     parentRefs: [{ name: edge-gateway }]
     hostnames: ["api.acme.com"]
     rules:
     - matches: [{ path: { type: PathPrefix, value: /v1/orders } }]
       filters:
       - type: ExtensionRef
         extensionRef: { group: gateway.envoyproxy.io, kind: SecurityPolicy, name: oauth-jwt }
       backendRefs:
       - name: orders-svc
         port: 8080
         weight: 100
   ```

4. **Centralize edge auth**: Validate OAuth 2.1 / OIDC JWTs at the gateway with cached JWKS; pass a verified claims header (e.g. `x-claims`) to backends; use mTLS or signed requests on the internal hop.

5. **Apply rate limiting and quotas**: Token bucket per `(tenant, route, method)` with daily quotas in addition to per-second limits. Return `429` with `Retry-After`; emit budget metrics for billing and abuse detection.

6. **Set timeouts, retries, and circuit breakers per route**: Document end-to-end budget; gateway timeout < client timeout - jitter; idempotent methods retry once; non-idempotent never retry without an idempotency key.

7. **Version and deprecate explicitly**: URL versioning (`/v1`, `/v2`) for public APIs; header versioning for internal. Maintain at most two live versions; publish change logs and Sunset dates.

8. **Instrument as the public SLO**: RED metrics per route, error budgets, structured access logs with `trace_id`, anomaly alerts. The gateway dashboard is the system's status page.

## Common Pitfalls

| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Gateway as business logic | Becomes a deployment bottleneck and SPOF | Keep policy declarative; logic in services or BFFs |
| One gateway for all channels | Mobile and partner needs collide with web | Add per-channel BFFs; share only the edge gateway |
| No schema enforcement | Backends return surprises; SDKs break | Validate against OpenAPI at the edge; CI lint |
| Per-request token introspection | Auth service becomes the bottleneck | Validate signatures locally with cached JWKS |
| No quotas, only rate limits | Tenant burns daily budget in seconds | Add daily quotas + per-second limits |
| Silent breaking changes | Customer outages, lost trust | Spectral diff in CI; Deprecation/Sunset headers; min deprecation window |

## Output Format

Deliver a gateway design: edge vs BFF topology, OpenAPI 3.1 specs and lint rules, Gateway API manifests, auth and token flow, rate-limit and quota matrix per tier, timeout/retry/circuit-breaker table, versioning and deprecation policy, observability schema with SLOs, and rollout/runbook.

## Authoritative References

- [OpenAPI 3.1 specification](https://spec.openapis.org/oas/v3.1.0)
- [Kubernetes Gateway API](https://gateway-api.sigs.k8s.io/)
- [Envoy Gateway documentation](https://gateway.envoyproxy.io/)
- [Sam Newman - Backends For Frontends](https://samnewman.io/patterns/architectural/bff/)
- [microservices.io - Pattern: API Gateway](https://microservices.io/patterns/apigateway.html)
- [OAuth 2.1 draft](https://datatracker.ietf.org/doc/draft-ietf-oauth-v2-1/)
- [OWASP API Security Top 10 (2023)](https://owasp.org/API-Security/editions/2023/en/0x00-header/)

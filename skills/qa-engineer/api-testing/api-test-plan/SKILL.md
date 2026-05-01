---
name: api-test-plan
description: Author a risk-based API test plan covering scope, contracts, environments, data, automation tooling, exit criteria, and observability. Use when standing up API testing for a new service or hardening an existing one.
source: self
date_added: 2026-04-30
---

# API Test Plan

A focused plan that turns an OpenAPI/AsyncAPI/gRPC spec into a layered test suite, environment strategy, and exit criteria stakeholders can sign off on.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Spec | OpenAPI 3.1 / AsyncAPI 3.0 / Protobuf + Buf |
| Functional runner | RestAssured, Karate, Postman/Newman, Bruno, hurl |
| Schema/contract | Schemathesis, Dredd, Pact 4.x, Spring Cloud Contract |
| Performance | k6 cloud, Gatling 3.13, Locust 3.x |
| Security | OWASP ZAP 2.16 baseline, 42Crunch, StackHawk |
| Mocks | WireMock 3, Microcks, Prism |
| CI gates | GitHub Actions / GitLab; PR + nightly + release |

## When to Use

- New API/microservice entering integration phase.
- Major version bump (semver MAJOR) or breaking change candidate.
- Migrating REST → gRPC/GraphQL or adding async events.
- Pre-launch readiness or compliance audit.

## Plan Structure

1. **Scope & risk** — list endpoints/topics; tag by criticality (revenue, PII, auth) and change frequency.
2. **Contracts** — source of truth (OpenAPI 3.1 in repo); validation strategy (lint with Spectral, diff with `oasdiff`).
3. **Test layers**
   - Unit: handlers, validators (mocked I/O).
   - Component: service + DB via Testcontainers.
   - Contract: consumer-driven (Pact) or provider verification.
   - Functional E2E: happy path + key negative paths + auth/permission matrix.
   - Non-functional: perf SLOs, security baseline, chaos.
4. **Test data** — synthetic generators (Faker, Snaplet), seed scripts, PII masking, idempotency keys.
5. **Environments** — local (compose/Testcontainers), ephemeral PR env, staging, prod-canary; matrix of which suites run where.
6. **Automation & CI** — gates: lint+contract on PR, full functional + perf smoke nightly, full perf weekly.
7. **Observability** — every test emits a `traceparent`; failed tests link to traces, logs, dashboards.
8. **Exit criteria** — coverage targets, defect thresholds, perf SLOs, zero unresolved P1/P2.

## Coverage Targets

- 100% of endpoints have at least one happy + one negative test.
- 100% of error response schemas asserted.
- Auth matrix: every endpoint × {anon, user, admin, expired, revoked} where applicable.
- Idempotency, pagination, rate-limit, and concurrency cases for write endpoints.

## Risk-Based Prioritization

| Tier | Examples | Test depth |
| --- | --- | --- |
| T1 | Auth, payments, PII reads/writes | Unit + contract + E2E + perf + security + chaos |
| T2 | Core domain reads/writes | Unit + contract + E2E |
| T3 | Admin/back-office | Functional smoke |
| T4 | Internal/experimental | Lint + smoke |

## Exit Criteria (template)

- All T1 endpoints: 100% pass on functional + contract suites.
- p95 latency ≤ SLO under target RPS for 30 min steady-state.
- Zero P1/P2 defects open; P3 with owner+date.
- ZAP baseline scan: 0 high, ≤ 5 medium with mitigations.
- Coverage report attached to release artifact.

## Common Pitfalls

| Pitfall | Avoidance |
| --- | --- |
| Plan written once, never updated | Treat plan as code; review at every MAJOR/MINOR |
| All tests in one giant E2E suite | Push down the pyramid; use contracts for cross-service |
| Hard-coded test data | Generators + factories + per-test isolation |
| Auth covered only on happy path | Build a permission matrix; generate parametrised tests |
| Perf "checked manually" | Automate with SLO assertions and trend dashboards |
| Schema drift ignored | `oasdiff` in CI; fail on breaking changes without a version bump |

## Output Format

A living doc (Markdown in repo) with: scope table, risk tiers, suite-to-layer matrix, environment matrix, CI gates, exit criteria, observability links, owners, review cadence.

## References

- OpenAPI Initiative — https://www.openapis.org/
- ISTQB Test Manager / Specialist syllabi
- Schemathesis docs — https://schemathesis.readthedocs.io/
- Pact docs — https://docs.pact.io/
- OWASP API Security Top 10 (2023)

---
name: api-test-automation
description: Implement automated API tests with RestAssured / Karate / pytest+httpx / Bruno / Newman, covering schema, auth, idempotency, pagination, error catalogs, and producing JUnit/Allure reports for CI. Use when wiring a new service into the test pyramid.
source: self
date_added: 2026-04-30
---

# API Test Automation

The practical engineering side of running API tests in CI: pick a runner that fits the language, structure tests by behavior, isolate data, report richly.

## Stack Baseline (2026)

| Stack | Recommended runner |
| --- | --- |
| JVM | RestAssured + JUnit 5 + AssertJ + Allure |
| Polyglot / readable | Karate 1.5 (Gherkin-style, built-in mocks) |
| Python | pytest 8 + httpx + Schemathesis + Hypothesis |
| Node/TS | Vitest + supertest / undici / Pact |
| Postman collections | Newman in CI; export to schema-aware framework when growing |
| GraphQL | `apollo-rover`, `graphql-codegen` clients + Vitest |
| gRPC | `grpcurl` smoke; clients via codegen + framework above |

## Test Structure

1. **Behavior-per-test** — one user-visible behavior per test (`shouldRejectWhenIdempotencyKeyReused`).
2. **Arrange-Act-Assert** — fixture builds preconditions; act issues request; assert checks status, headers, body shape, body values, side effects.
3. **Schema assertion baked in** — a base helper validates response against OpenAPI on every call.
4. **Trace propagation** — each test injects a `traceparent`; log it on failure.

## Reusable Helpers

- `ApiClient` with auth, base URL, retry policy, schema validation.
- `DataFactory` per resource (`UserFactory.create()`).
- `ProblemAssert` for RFC 9457 error responses.
- Snapshot helpers with PII masking.

## RestAssured Snippet

```java
@Test
void creates_idempotent_order() {
  var key = UUID.randomUUID().toString();
  var first = api.post("/orders", Map.of("sku","X"), Map.of("Idempotency-Key", key));
  first.then().statusCode(201).body(matchesJsonSchemaInClasspath("order.json"));
  var second = api.post("/orders", Map.of("sku","X"), Map.of("Idempotency-Key", key));
  second.then().statusCode(200).body("id", equalTo(first.path("id")));
}
```

## CI Wiring

- JUnit XML → GitHub/GitLab test summary.
- Allure or ReportPortal for trends.
- OTel exporter for test traces; link from failed tests to APM.
- Shard via `-Pgroups=...` and matrix jobs for sub-3-min PR feedback.
- Cache dependency layers; warm Testcontainers images.

## Coverage Beyond Happy Paths

- 401/403 matrix per endpoint.
- Pagination: page sizes, missing/oversized.
- Idempotency: duplicate keys, expired keys.
- Concurrency: parallel writes for race conditions.
- Error catalog: each documented error reproduced and asserted.
- Negative payloads (missing fields, wrong types) sourced from Schemathesis.

## Common Pitfalls

- Postman collections in CI without versioning — hard to review.
- Hardcoded staging URLs and tokens — use env config + secret store.
- Tests that share global state (e.g., one user) — per-test factories.
- Over-asserting body — break on every benign change. Assert by schema + key fields only.
- Sleep loops on async operations — use Awaitility/poll.

## Output

- Test project per service or shared monorepo module.
- CI gates: smoke on PR, regression on merge, full nightly.
- Allure/ReportPortal trend dashboards; flake report.

## References

- RestAssured — https://rest-assured.io/
- Karate — https://github.com/karatelabs/karate
- httpx — https://www.python-httpx.org/
- Allure — https://allurereport.org/
- ISTQB Test Automation Engineer syllabus

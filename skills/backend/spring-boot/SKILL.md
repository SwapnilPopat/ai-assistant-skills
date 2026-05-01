---
name: spring-boot
description: Spring Boot backend master skill that routes tasks to the right module for API design, coding conventions, data persistence, security, testing, observability, performance, containerization, and microservices. Use when starting or implementing any Spring Boot backend task.
context: fork
agent: general-purpose
allowed-tools: Read, Grep, Glob, Write, Edit
---

# Spring Boot Master Skill

Central entry point for Spring Boot backend work on the current GA line (Spring Boot 3.5+, Spring Framework 6.2+, Java 21 LTS or Java 25 LTS). Routes a task to the right specialized module, applies non-negotiable guardrails, and enforces production quality gates.

## Context

You are implementing, reviewing, or planning a Spring Boot backend task. Your role is to map the task to one or more focused modules, apply baseline guardrails, and avoid the most common production failure modes (N+1, leaky error contracts, unbounded pagination, missing observability, insecure defaults).

## Stack Baseline (2025/2026)

Use these versions as the default unless the team has pinned otherwise:

| Component | Default | Notes |
| --- | --- | --- |
| Java | 21 LTS (or 25 LTS) | Spring Boot 3.x requires Java 17+; 21+ unlocks virtual threads. |
| Spring Boot | 3.5.x (latest patch) | 3.x line; Spring Boot 2.7 is end-of-OSS-support since Nov 2023. |
| Spring Framework | 6.2.x | Bundled by Boot 3.5; brings JSpecify nullness, default value support. |
| Build | Maven 3.9+ or Gradle 8.x | Use the Spring Boot plugin and `dependency-management`. |
| HTTP server | Embedded Tomcat 10.1 (Jakarta EE 10) | Switch to Undertow/Jetty only with a stated reason. |
| Concurrency | Virtual threads (`spring.threads.virtual.enabled=true`) | For blocking I/O workloads on JDK 21+. |
| Observability | Micrometer 1.13+ + OpenTelemetry exporter | Replaces Spring Cloud Sleuth (removed). |
| Error contract | RFC 9457 `ProblemDetail` | Built into Spring Framework 6 (`org.springframework.http.ProblemDetail`). |
| Native image | Spring AOT + GraalVM 21+ | Optional; opt in per service. |

Hard breaking changes to remember: `javax.*` -> `jakarta.*`, Spring Cloud Sleuth -> Micrometer Tracing, `WebSecurityConfigurerAdapter` removed -> component-based `SecurityFilterChain`.

## Task-to-Module Routing

| Task Type | Load These Modules |
| --- | --- |
| New service bootstrap, config, actuator, profiles | [spring-boot-foundation](./spring-boot-foundation/) |
| Controller, validation, ProblemDetail, pagination, versioning | [spring-boot-rest-api-patterns](./spring-boot-rest-api-patterns/) |
| Layering, naming, DI, transactions, Redis keys, config props | [spring-boot-coding-conventions](./spring-boot-coding-conventions/) |
| JPA entities, repositories, fetch strategy, migrations | [spring-boot-data-jpa](./spring-boot-data-jpa/) |
| Domain exceptions, `@RestControllerAdvice`, error catalog | [spring-boot-exception-handling](./spring-boot-exception-handling/) |
| AuthN/AuthZ, OAuth2 RS, CORS, CSRF, headers, secrets | [spring-boot-security-hardening](./spring-boot-security-hardening/) |
| JUnit 5, MockMvc, slice tests, Testcontainers, contract tests | [spring-boot-testing-strategy](./spring-boot-testing-strategy/) |
| Structured logs, MDC, Micrometer metrics, OTel traces | [spring-boot-logging-monitoring](./spring-boot-logging-monitoring/) |
| N+1, keyset pagination, caching, batching, virtual threads | [spring-boot-performance](./spring-boot-performance/) |
| Image build, probes, resource limits, rollout safety | [spring-boot-docker-kubernetes](./spring-boot-docker-kubernetes/) |
| Service boundaries, gateway, discovery, async messaging | [spring-boot-microservices-basics](./spring-boot-microservices-basics/) |

## Recommended Combination Patterns

| Scenario | Suggested Module Combination |
| --- | --- |
| New CRUD API feature | foundation + rest-api-patterns + coding-conventions + data-jpa + testing-strategy |
| Public API hardening | rest-api-patterns + security-hardening + exception-handling + logging-monitoring |
| Performance tuning sprint | performance + data-jpa + logging-monitoring + testing-strategy |
| Production release readiness | foundation + security-hardening + logging-monitoring + testing-strategy + docker-kubernetes |
| Monolith to service extraction | microservices-basics + rest-api-patterns + exception-handling + logging-monitoring |
| Native image / fast cold-start | foundation + performance + docker-kubernetes |

## Non-Negotiable Guardrails

Run these checks regardless of task size. A PR that violates any of them should be blocked or have an explicit, recorded waiver.

1. **Layering.** No controller -> repository shortcut. No domain code importing `org.springframework.web.*` or `jakarta.persistence.*`.
2. **N+1.** No JPA association traversal inside a loop without an explicit fetch join, `@EntityGraph`, or batched `IN` query. Verified with a query-count test.
3. **Pagination.** No unbounded list endpoint. Cap `size` (default <=100). For datasets >100k rows or deep pages, use keyset/cursor pagination, not `OFFSET`.
4. **Error contract.** All API errors return `application/problem+json` (RFC 9457) with stable `type` URI and machine-readable `code`. No stack traces in responses.
5. **Secrets.** No secrets, tokens, PII, or `Authorization` headers in logs. Secrets injected via env, K8s `Secret`, or external vault.
6. **Cache.** Every cache write has an explicit TTL and a namespaced key. No unbounded local caches.
7. **Transactions.** `@Transactional` lives on application/service methods, not controllers. Read paths use `readOnly = true`.
8. **Security defaults.** `SecurityFilterChain` deny-by-default, CSRF policy explicit, CORS allow-list (no `*` in prod), HSTS enabled in non-local profiles.
9. **Observability.** Liveness + readiness probes, structured JSON logs in non-local profiles, Micrometer metrics exposed, trace context propagated.
10. **Reproducibility.** Pinned dependency versions (Spring Boot BOM), pinned base image digest, deterministic build (no `LATEST`).

## Execution Workflow

1. **Classify** the task (new feature, hardening, perf, release, decomposition).
2. **Select** 1-3 modules from the routing table; load combination pattern if it matches.
3. **Implement** following each module's rules and code patterns.
4. **Verify** against the 10 guardrails above.
5. **Test** with the appropriate slice/integration tier (see testing-strategy).
6. **Operate** by checking logs, metrics, and probe behavior in a real environment before declaring done.

## Output Format

When this master skill is invoked, return:

1. Classified task type and selected modules (with one-line rationale each).
2. Concrete implementation plan or change checklist with file/path targets.
3. Code/config snippets for the critical decisions.
4. Validation matrix: tests added, metrics/logs to inspect, security checks, perf checks.
5. Residual risks and explicit follow-ups (with owner if known).

## Authoritative References

- Spring Boot reference: https://docs.spring.io/spring-boot/index.html
- Spring Boot 3.x release notes: https://github.com/spring-projects/spring-boot/wiki
- Spring Framework reference: https://docs.spring.io/spring-framework/reference/
- Spring Security reference: https://docs.spring.io/spring-security/reference/
- Spring Data JPA reference: https://docs.spring.io/spring-data/jpa/reference/
- Micrometer: https://micrometer.io/docs
- OpenTelemetry Java: https://opentelemetry.io/docs/languages/java/
- RFC 9457 (Problem Details for HTTP APIs): https://www.rfc-editor.org/rfc/rfc9457.html
- Twelve-Factor App: https://12factor.net/
- OWASP API Security Top 10 (2023): https://owasp.org/API-Security/editions/2023/en/0x00-header/
- Java Virtual Threads (JEP 444): https://openjdk.org/jeps/444

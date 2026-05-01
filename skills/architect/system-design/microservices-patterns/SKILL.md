---
name: microservices-patterns
description: Apply saga, outbox, circuit breaker, bulkhead, and idempotency patterns to keep distributed services correct under failure. Use when designing cross-service workflows that must remain consistent and observable in production.
---

# Microservices Patterns

Distributed systems fail partially. These patterns keep workflows correct, latency bounded, and operations debuggable when networks, queues, or services misbehave.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Orchestration sagas | Temporal 1.24, Restate, AWS Step Functions, Camunda 8 |
| Choreography bus | Kafka 3.7 / Confluent, AWS EventBridge, NATS JetStream 2.10 |
| Outbox / CDC | Debezium 2.x, Postgres 17 logical replication, transactional outbox |
| Schema | AsyncAPI 3.0, Avro / Protobuf with Confluent Schema Registry, JSON Schema 2020-12 |
| Resilience libs | Resilience4j, Polly v8, Failsafe, Envoy / mesh-level retries and outlier detection |
| API contracts | OpenAPI 3.1, gRPC, Pact for consumer-driven contract tests |
| Observability | OpenTelemetry 1.x traces + metrics + logs, exemplar-linked SLOs |

## When to Use
- A workflow spans two or more services or data stores and must end consistently.
- Synchronous fan-out is causing tail-latency or cascading failures.
- Retries, replays, or duplicate deliveries are producing duplicate side effects.
- Building any new write path that touches money, inventory, or regulated data.

## Prerequisites
- Service catalog with owners, SLOs, and dependency graph.
- Message broker or workflow engine with at-least-once delivery and DLQ support.
- OTel-instrumented services with a shared trace context (W3C `traceparent`).
- Agreed correlation ID and idempotency-key conventions across teams.

## Instructions

1. **Classify each cross-service workflow**: Decide sync RPC (low latency, tight coupling) vs async saga (loose coupling, eventual consistency). Money movement and inventory reservation almost always belong in a saga.

2. **Design the saga**: Choose orchestration (Temporal, Step Functions) for complex flows needing visibility and human intervention; choreography (Kafka events) for simple, stable flows. Define compensating actions for every step.

   ```mermaid
   sequenceDiagram
     participant O as Order Svc
     participant P as Payment Svc
     participant I as Inventory Svc
     participant S as Shipping Svc
     O->>P: AuthorizePayment(orderId, amt) [Idem-Key]
     P-->>O: Authorized
     O->>I: ReserveStock(orderId, items)
     I-->>O: Reserved
     O->>S: ScheduleShipment(orderId)
     S--xO: Failed
     O->>I: ReleaseStock(orderId)  %% compensation
     O->>P: VoidAuthorization(orderId)
   ```

3. **Make every command idempotent**: Require an `Idempotency-Key` header (UUID v7 or business key). Persist `(key -> result)` for a deduplication window of at least 24h. Replays must return the original result, not re-execute.

4. **Use the transactional outbox**: When a service writes state and emits an event, write both in one local transaction to an `outbox` table; a relay (Debezium) publishes to Kafka. This eliminates dual-write inconsistency.

   ```sql
   BEGIN;
     UPDATE orders SET status = 'PAID' WHERE id = $1;
     INSERT INTO outbox(aggregate_id, type, payload, occurred_at)
     VALUES ($1, 'OrderPaid', $2, now());
   COMMIT;
   ```

5. **Apply resilience at the call site**: Per dependency, set timeout, retry with jittered exponential backoff, circuit breaker (e.g., 50% errors over 30s opens for 60s), bulkhead (bounded concurrency), and a documented fallback (cached value, degraded mode, queue for later).

6. **Version contracts safely**: Treat OpenAPI / AsyncAPI / Protobuf as the source of truth; only additive changes without bumping the major version; run consumer-driven contract tests (Pact) in CI.

7. **Instrument and SLO every step**: Propagate `traceparent`, attach `order.id`, `idempotency.key`, and `saga.step` as span attributes. Define SLOs per workflow (e.g., 99.9% of orders complete within 5s) and burn-rate alerts.

## Common Pitfalls

| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Distributed two-phase commit | Locks across services, poor availability | Use sagas with compensations; never 2PC across services |
| Dual write to DB and broker | Lost or duplicate events on partial failure | Transactional outbox + CDC |
| Retries without idempotency | Duplicate charges, duplicate orders | Mandatory idempotency key + dedup table |
| Open-loop circuit breaker | Errors keep cascading | Always pair breaker with fallback and alert |
| Synchronous fan-out chains | Tail-latency multiplies, cascading timeouts | Convert to async events or aggregate via BFF |
| Schema drift | Consumers break silently | Schema registry + CI contract tests + compatibility rules |

## Output Format

Produce a patterns spec per workflow: sequence diagram, chosen pattern (orchestration vs choreography), event/command schemas, idempotency and retry policy, compensation steps, resilience config (timeouts, breakers, bulkheads), SLOs, and observability attributes.

## Authoritative References

- [microservices.io patterns catalog (Chris Richardson)](https://microservices.io/patterns/index.html)
- [Pattern: Saga](https://microservices.io/patterns/data/saga.html)
- [Pattern: Transactional Outbox](https://microservices.io/patterns/data/transactional-outbox.html)
- [Temporal documentation](https://docs.temporal.io/)
- [Resilience4j documentation](https://resilience4j.readme.io/)
- [AsyncAPI 3.0 specification](https://www.asyncapi.com/docs/reference/specification/v3.0.0)
- [W3C Trace Context](https://www.w3.org/TR/trace-context/)

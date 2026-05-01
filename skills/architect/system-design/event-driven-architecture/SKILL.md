---
name: event-driven-architecture
description: Design event-first systems with Kafka or EventBridge, AsyncAPI 3.0 contracts, schema registry, and effectively-once semantics. Use when services must scale, evolve, and recover independently while sharing facts as events.
---

# Event-Driven Architecture

Treat events as the durable contract between services and time. Producers emit immutable facts; consumers project them into local state. Schemas, partitioning, and ordering are part of the architecture, not afterthoughts.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Log / broker | Kafka 3.7 (KRaft), Confluent Cloud, Redpanda 24, AWS MSK; AWS EventBridge for SaaS / cross-account |
| Streaming | Apache Flink 1.20, Kafka Streams, ksqlDB, Materialize |
| Schema | AsyncAPI 3.0, Avro or Protobuf in Confluent Schema Registry / Apicurio with FULL_TRANSITIVE compatibility |
| Outbox / CDC | Debezium 2.x, Postgres 17 logical replication |
| Delivery semantics | Idempotent producers, transactions, consumer dedup with idempotency keys |
| DLQ / replay | Per-topic DLQ, tiered storage (Kafka Tiered Storage), replay tooling |
| Observability | OpenTelemetry messaging semconv, consumer lag SLOs, end-to-end trace via `traceparent` headers |

## When to Use
- Multiple consumers need the same facts at their own pace.
- Services must remain available when peers are down.
- Audit, replay, or rebuilding read models is a requirement.
- Workflows are inherently asynchronous (notifications, ETL, ML pipelines).

## Prerequisites
- Domain model with clear aggregates and events (event-first or DDD discovery done).
- Operated streaming platform with HA, retention policy, and tiered storage where needed.
- Schema registry and CI checks for compatibility.
- Tracing and metrics pipeline that can correlate producer and consumer spans.

## Instructions

1. **Distinguish event styles**: Pick deliberately per topic. Notification events carry minimal data; event-carried state transfer carries full snapshot; event sourcing makes the log the system of record. Mixing styles silently is a top source of pain.

2. **Model events with the domain**: Name events as past-tense facts (`OrderPlaced`, `PaymentCaptured`) tied to an aggregate. Include `event_id`, `occurred_at`, `aggregate_id`, `version`, `causation_id`, `correlation_id`.

   ```mermaid
   flowchart LR
       OS[Order Service] -->|OrderPlaced v2| K[(Kafka topic: orders.v2)]
       K --> PS[Payment Service]
       K --> SS[Shipping Service]
       K --> AN[Analytics / Lakehouse]
       PS -->|PaymentCaptured v1| K2[(payments.v1)]
   ```

3. **Define the AsyncAPI contract**: Treat AsyncAPI 3.0 as the public interface; review changes like APIs.

   ```yaml
   asyncapi: 3.0.0
   info: { title: Orders, version: 2.0.0 }
   channels:
     orderPlaced:
       address: orders.v2
       messages:
         OrderPlaced:
           contentType: application/avro
           schemaFormat: application/vnd.apache.avro;version=1.11.0
           payload: { $ref: 'schemas/OrderPlaced.avsc' }
   ```

4. **Choose partitioning and ordering**: Partition by aggregate ID to preserve per-aggregate order; size partitions to expected consumer throughput; document hot-key risks.

5. **Engineer effectively-once semantics**: Use idempotent producers and Kafka transactions for atomic write+publish; consumers persist `(event_id -> processed_at)` for dedup; combine with the transactional outbox on the producer side.

6. **Plan schema evolution**: Configure FULL_TRANSITIVE compatibility; only add optional fields with defaults; create new topic versions (`.v2`) for breaking changes and run dual-publish during migration.

7. **Operate the platform**: Define retention (time + size + tiered), DLQ topics with replay runbooks, consumer-lag SLOs, and chaos drills (broker loss, partition reassignment, schema-registry outage).

## Common Pitfalls

| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| RPC over events | Request/reply over a log re-creates tight coupling | Keep events as facts; use APIs for synchronous queries |
| No schema registry | Silent breaking changes, unparseable messages | Mandatory registry + CI compatibility checks |
| Wrong partition key | Hot partitions, lost ordering guarantees | Partition by aggregate; measure skew, repartition early |
| At-least-once without dedup | Duplicate side effects | Persist event IDs at consumers; use idempotency keys |
| Unbounded retention or none | Storage blowups or lost replay capability | Set per-topic retention; use tiered storage for long history |
| Hidden DLQs | Silent data loss and unhealable backlogs | Alert on DLQ depth; document replay runbooks |

## Output Format

Deliver an EDA design pack: event catalog (name, owner, schema, partition key, retention), AsyncAPI 3.0 documents, topic naming and versioning policy, delivery-semantics matrix, DLQ and replay runbook, observability schema, and an evolution plan with deprecation windows.

## Authoritative References

- [AsyncAPI 3.0 specification](https://www.asyncapi.com/docs/reference/specification/v3.0.0)
- [Apache Kafka documentation](https://kafka.apache.org/documentation/)
- [Confluent Schema Registry](https://docs.confluent.io/platform/current/schema-registry/index.html)
- [Designing Event-Driven Systems (Confluent, Ben Stopford)](https://www.confluent.io/designing-event-driven-systems/)
- [Martin Fowler - What do you mean by Event-Driven?](https://martinfowler.com/articles/201701-event-driven.html)
- [AWS EventBridge documentation](https://docs.aws.amazon.com/eventbridge/)
- [OpenTelemetry messaging semantic conventions](https://opentelemetry.io/docs/specs/semconv/messaging/)

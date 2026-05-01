---
name: message-queues
description: Choose, configure, and operate message brokers (Kafka, RabbitMQ, SQS/SNS, Pub/Sub, NATS) with the right delivery, ordering, retention, and DLQ semantics. Use when picking a broker or hardening producers/consumers.
source: self
date_added: 2026-04-30
---

# Message Queues & Streaming Brokers

Pick the right broker for the job and operate it with explicit guarantees. Pair with [event-driven-messaging](../event-driven-messaging/) for design patterns.

## When to Use

- Selecting a broker for a new system.
- Configuring producers/consumers for correctness under failure.
- Diagnosing duplicates, lag, rebalancing, or message loss.
- Sizing partitions, retention, and consumer concurrency.

## Broker Selection

| Need | Pick |
| --- | --- |
| High-throughput log/replay, stream processing, ordered per key | **Kafka** (or Redpanda, Warpstream, MSK) |
| Classic work queue, complex routing, low ops on small scale | **RabbitMQ** |
| Managed pub/sub on AWS, fan-out + filtering | **SNS + SQS** |
| Managed pub/sub on GCP with global routing | **Google Pub/Sub** |
| Lightweight, low-latency, edge/microservice messaging | **NATS / NATS JetStream** |
| Durable streams on Azure | **Event Hubs** (Kafka-compatible) or Service Bus |
| Simple async between services in K8s, no replay | **Redis Streams** (small scale only) |

Default: **Kafka** for streaming/event log; **SQS** (or RabbitMQ) for task queues. Avoid Redis as a primary durable broker.

## Delivery & Ordering Cheat Sheet

| Broker | Delivery | Ordering | Replay |
| --- | --- | --- | --- |
| Kafka | At-least-once (exactly-once with idempotent + transactional producer) | Per partition | Yes, by offset |
| RabbitMQ | At-least-once (manual ack); at-most-once (auto-ack) | Per queue (single consumer) | No (consume removes) |
| SQS Standard | At-least-once | None | No |
| SQS FIFO | Exactly-once (within dedupe window) | Per `MessageGroupId` | No |
| Pub/Sub | At-least-once (exactly-once subscription option) | Per ordering key | Limited (snapshot/seek) |
| NATS JetStream | At-least-once / exactly-once (per-stream) | Per subject | Yes |

## Producer Rules

1. **Idempotent producers.** Kafka: `enable.idempotence=true` + `acks=all`. SQS FIFO: `MessageDeduplicationId`.
2. **Synchronous on critical paths only when needed.** Async send + batch for throughput; await the future when you must confirm durability.
3. **Partition/route by aggregate id** when per-entity order matters.
4. **Set timeouts and max retries explicitly.** Fail loudly to the outbox relay rather than silently dropping.
5. **Compress** large payloads (`zstd` / `lz4`) and consider claim-check for >1 MB.

## Consumer Rules

1. **Idempotent processing.** Track `event_id` in an inbox table or use upserts.
2. **Manual acknowledgment after success.** Never ack before the side effect is durable.
3. **Tune prefetch / `max.poll.records`** so processing time fits within the visibility/poll timeout.
4. **Backoff and DLQ.** Exponential backoff with a cap; after N attempts, dead-letter with full context.
5. **Graceful shutdown.** Stop polling, finish in-flight, commit, then exit.
6. **Watch lag.** Alert on consumer lag and rebalance frequency.

## Kafka Specifics

- `min.insync.replicas=2` with `replication.factor=3` for durability; `acks=all` on producer.
- Plan partitions for peak parallelism (`num_partitions >= max_consumers_in_group`). Increasing partitions later breaks per-key ordering.
- Retention by time and size; compacted topics for keyed state snapshots.
- Schema Registry with backward-compatible evolution; reject breaking schemas in CI.
- Use the transactional API for outbox-style atomicity across DB+Kafka via CDC (Debezium) — generally cleaner than producer transactions across systems.

## RabbitMQ Specifics

- Quorum queues over classic mirrored queues.
- Publisher confirms + mandatory routing; handle returns.
- TTL + DLX (dead-letter exchange) per queue.
- Avoid using RabbitMQ as an event store — it's a queue, not a log.

## SQS / SNS Specifics

- Standard for throughput, FIFO for order/dedupe (300 TPS or 3000 with batching, per group).
- Visibility timeout > worst-case processing time; extend during long jobs.
- Redrive policy to a DLQ with a `maxReceiveCount` (typically 3-5).
- Use SNS -> SQS fan-out with subscription filter policies, not consumer-side filtering.

## Anti-Patterns

- Kafka with `acks=1` for financial data.
- Auto-ack consumers that lose messages on crash.
- "Exactly once" claims without designing idempotent consumers.
- One huge partition for everything (kills parallelism); or one partition per entity (kills throughput).
- Long-running handlers without heartbeating / visibility extension.
- Treating DLQ as the answer instead of fixing the bug — DLQs need alerts and replay tooling.
- Schema changes via "we'll update consumers later".

## Operational Checklist

- Brokers monitored: throughput, partition count, ISR, consumer lag, queue depth, DLQ size.
- Backups / mirroring strategy for managed brokers (Kafka MirrorMaker 2 or managed equivalents).
- Capacity model documented (peak msgs/s, payload size, retention).
- Runbook covers: stuck consumer, DLQ replay, broker failover, partition reassignment.
- Load test reproduces 2x peak before go-live.

## References

- Kafka docs: https://kafka.apache.org/documentation/
- RabbitMQ docs: https://www.rabbitmq.com/documentation.html
- AWS SQS dev guide
- Google Pub/Sub overview
- Confluent: Exactly-Once Semantics

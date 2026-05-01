---
name: event-driven-messaging
description: Design event-driven backend systems with clear event contracts, choreography vs orchestration, idempotency, ordering, and outbox/inbox patterns. Use when introducing async messaging, decoupling services, or building event-sourced or CQRS systems.
source: self
date_added: 2026-04-30
---

# Event-Driven Messaging

Design async, message-based systems that stay correct under retries, reordering, and partial failure. Pair with [message-queues](../message-queues/) for broker-specific guidance.

## When to Use

- Decomposing a monolith or coupling two services without sync calls.
- Introducing domain events, integration events, or event sourcing.
- Choosing between choreography and orchestration (sagas).
- Hardening an existing event flow against duplicates, ordering, or loss.

## Core Concepts

| Term | Definition |
| --- | --- |
| Domain event | Immutable fact internal to a bounded context (`OrderPlaced`). |
| Integration event | Fact published across context boundaries; versioned schema. |
| Command | Imperative request to change state (`PlaceOrder`); single recipient. |
| Choreography | Services react to events independently — high autonomy, harder global view. |
| Orchestration | A coordinator (saga) drives a sequence of commands — easier debugging, central coupling. |
| Outbox | Events written in the same DB transaction as state, then relayed. |
| Inbox | Persisted record of processed events for idempotent consumption. |

## Core Principles

1. **Events are facts, named in past tense.** `PaymentCaptured`, not `CapturePayment`.
2. **Schema is a contract.** Use Avro/Protobuf/JSON Schema with a registry. Backward-compatible by default; breaking change = new version (`v2`) and a migration window.
3. **At-least-once delivery is the default.** Consumers must be idempotent (dedupe by event id).
4. **Order is per-key, not global.** Partition by aggregate id when ordering matters.
5. **Atomic publish.** Use the **transactional outbox** pattern; never write to DB and broker in two separate operations and hope.
6. **Poison messages have a home.** Retry with backoff, then dead-letter queue with alerting and a replay tool.
7. **Sagas, not distributed transactions.** Compensate forward; design rollback semantics per step.
8. **Observe end-to-end.** Propagate trace context (W3C `traceparent`) through message headers.

## Patterns

- **Transactional outbox + relay (CDC or polling).**
- **Inbox table** (consumer-side dedupe by `event_id`).
- **Saga** — orchestrated (state machine) or choreographed (chain of events).
- **Event sourcing** — store events as the source of truth; project read models. Use only when audit/replay justify the complexity.
- **CQRS** — split write and read models. Often pairs with events but does not require event sourcing.
- **Event-carried state transfer** — event includes the data consumers need, reducing callbacks.
- **Claim check** — for large payloads, store blob and pass a reference.

## Anti-Patterns

- Treating events as RPC ("publish then poll for response").
- Mutable events ("we updated the OrderPlaced event").
- Synchronous calls inside event handlers that recreate the coupling you tried to remove.
- Global ordering assumptions across partitions.
- One mega-topic per system. Topics should align to bounded contexts and event types.
- DLQ that nobody reads.
- Schema changes without a registry or compatibility check.

## Decision Guide

| Question | Lean toward |
| --- | --- |
| Is the workflow a long-lived business process with rollback? | Saga (orchestrated for clarity). |
| Need full audit trail and replayable state? | Event sourcing. |
| Read and write models have very different shapes/loads? | CQRS. |
| Just decoupling two services, no complex flow? | Pub/sub with outbox + idempotent consumers. |
| Strict ordering across all events? | Reconsider — usually you only need per-aggregate order. |

## Quality Gates

- Every event type has: name, owning context, version, schema in registry, example payload, and consumer list documented.
- Every consumer is idempotent (test: replay the same message N times -> identical state).
- Outbox + relay covers all state-changing operations that publish events.
- DLQ has alerting and a documented replay procedure.
- Distributed traces span producer -> broker -> consumer.
- Contract tests run against published schemas in CI.

## References

- Designing Data-Intensive Applications (Kleppmann), Ch. 11
- Enterprise Integration Patterns (Hohpe, Woolf)
- microservices.io patterns: Saga, Transactional Outbox, CQRS, Event Sourcing
- AsyncAPI: https://www.asyncapi.com/
- CloudEvents spec: https://cloudevents.io/

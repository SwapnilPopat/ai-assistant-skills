---
name: domain-driven-design
description: Apply strategic and tactical DDD - bounded contexts, aggregates, ubiquitous language, context maps - to align software with the business domain. Use when modeling complex domains, designing service boundaries, or aligning multiple teams on shared meaning.
---

# Domain-Driven Design

Use DDD to make the domain explicit in the code, draw boundaries that match how the business changes, and keep distributed teams from talking past each other. Strategic DDD shapes the architecture; tactical DDD shapes the code inside each context.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Discovery | EventStorming (big picture, process, design), Domain Storytelling, Example Mapping |
| Strategic modeling | Context Mapper DSL, Wardley Mapping, Core Domain Charts |
| Tactical building blocks | Aggregates, Entities, Value Objects, Domain Events, Repositories, Domain Services |
| Languages / frameworks | Java 21 + Spring Modulith, .NET 9, Kotlin, TypeScript with NestJS, Scala / F# for FP-DDD |
| Persistence | Postgres 17, EventStoreDB 24, Marten, Axon Framework 4, jOOQ / EF Core 9 |
| Architecture testing | ArchUnit, ts-arch, NetArchTest enforcing context boundaries |
| Integration | Domain events via Kafka / EventBridge, Anti-Corruption Layers, Open Host Service + Published Language |

## When to Use
- The domain is non-trivial, evolving, and central to competitive advantage.
- Multiple teams or services keep stepping on each other's models.
- Existing code uses anemic models and business rules leak into controllers and SQL.
- Designing or refactoring service boundaries before extraction.

## Prerequisites
- Access to domain experts and the time to run discovery workshops.
- Willingness to make code reflect the language used by the business.
- A test culture (unit + architecture tests) to keep boundaries honest.
- Basic agreement on persistence and messaging stacks.

## Instructions

1. **Run discovery workshops**: Use EventStorming to surface domain events, commands, actors, policies, and aggregates. Capture the ubiquitous language verbatim - if the business says "shipment", code must not call it "delivery_record".

2. **Draw the strategic context map**: Identify bounded contexts and the relationships between them (Partnership, Customer-Supplier, Conformist, ACL, Open Host Service, Published Language, Shared Kernel, Separate Ways). Mark Core, Supporting, and Generic subdomains - invest engineering depth in Core.

   ```mermaid
   flowchart LR
     subgraph Core[Core: Pricing]
       PR[Pricing Context]
     end
     subgraph Supporting[Supporting]
       OR[Ordering Context]
       INV[Inventory Context]
     end
     subgraph Generic[Generic]
       ID[Identity Context]
     end
     OR -- Customer/Supplier --> PR
     OR -- ACL --> ID
     INV -- Published Language (events) --> OR
   ```

3. **Design tactical building blocks per context**: Define aggregates as transactional consistency boundaries; protect invariants in the aggregate root; expose only the root via repositories.

   ```kotlin
   class Order private constructor(val id: OrderId, private val lines: MutableList<OrderLine>) {
     fun addLine(sku: Sku, qty: Quantity, unitPrice: Money) {
       require(qty.value > 0) { "qty must be positive" }
       require(lines.size < 100) { "max 100 lines per order" }
       lines += OrderLine(sku, qty, unitPrice)
     }
     fun total(): Money = lines.fold(Money.ZERO) { acc, l -> acc + l.subtotal() }
     companion object { fun open(id: OrderId) = Order(id, mutableListOf()) }
   }
   ```

4. **Use value objects relentlessly**: `Money`, `Email`, `Sku`, `OrderId` - immutable, self-validating, with meaningful equality. They eliminate primitive obsession and document invariants.

5. **Publish domain events at aggregate boundaries**: Aggregates emit past-tense events on state change; an outbox publishes them for other contexts. This is the seam for integration without leaking the model.

6. **Protect contexts with ACLs and Published Languages**: When integrating with legacy or third-party models, translate at the boundary. Never let an external schema dictate your domain model.

7. **Encode boundaries in tests**: Architecture tests fail builds when one context imports another's internals or when persistence types leak into the domain layer.

## Common Pitfalls

| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Anemic domain model | Business rules scatter into services and SQL | Push behavior into aggregates and value objects; review for primitives |
| Aggregates too large | Long transactions, lock contention | Split by true invariants; cross-aggregate consistency via events |
| One model for the whole company | Endless meeting and merge conflicts | Multiple bounded contexts; explicit context map |
| Shared database across contexts | Hidden coupling, blocked refactors | One schema per context; integrate via APIs/events |
| DDD-as-architecture-only | Diagrams without code change | Tactical patterns in code + arch tests |
| Ignoring Core vs Generic | Over-engineering Generic, under-investing in Core | Map subdomains; buy Generic, build Core |

## Output Format

Deliver a DDD design pack: ubiquitous language glossary per context, EventStorming photos or transcript, context map with relationship types, subdomain classification (Core / Supporting / Generic), aggregate list with invariants, sample tactical code, integration contracts, and architecture tests enforcing boundaries.

## Authoritative References

- [Domain-Driven Design Reference (Eric Evans)](https://www.domainlanguage.com/ddd/reference/)
- [Implementing Domain-Driven Design (Vaughn Vernon)](https://vaughnvernon.com/?page_id=168)
- [Martin Fowler - BoundedContext](https://martinfowler.com/bliki/BoundedContext.html)
- [Context Mapper DSL](https://contextmapper.org/)
- [EventStorming (Alberto Brandolini)](https://www.eventstorming.com/)
- [Team Topologies](https://teamtopologies.com/)
- [Domain Storytelling](https://domainstorytelling.org/)

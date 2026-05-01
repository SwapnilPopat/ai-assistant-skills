---
name: data-partitioning
description: Design sharding, consistent hashing, hot-key avoidance, and multi-region partitioning strategies. Use when a single database or region can no longer meet throughput, storage, latency, or residency requirements.
---

# Data Partitioning

Partitioning is how a dataset stops being one thing. The right key, scheme, and rebalancing plan turn a contended single node into linearly scalable storage; the wrong choices create hot shards, expensive cross-partition queries, and outages on resize.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Distributed SQL | CockroachDB 24, YugabyteDB 2.21, Google Spanner, TiDB 8 |
| Sharded SQL | Postgres 17 + Citus 12, Vitess 20 (MySQL), AWS Aurora Limitless |
| Wide column / KV | Cassandra 5, ScyllaDB 6, DynamoDB, Bigtable |
| Document | MongoDB 7 sharded clusters, CosmosDB |
| Streaming partitions | Kafka 3.7 (partition by key), Kinesis Data Streams |
| Hashing | Consistent hashing with virtual nodes; rendezvous (HRW) hashing |
| Multi-region | Active-active geo-partitioning, follower reads, regional tables |

## When to Use
- Write throughput or storage exceeds a single primary's headroom.
- p99 latency is dominated by lock or IO contention on a few rows.
- Data residency (EU, US, IN) requires data to live in specific regions.
- A tenant or key receives orders-of-magnitude more traffic than the median.

## Prerequisites
- Access patterns documented: top queries, read/write ratio, cardinality of candidate keys.
- Per-key traffic distribution (heatmap or histogram of access by key).
- SLOs for latency, durability, and consistency per workload.
- Backup, restore, and capacity-plan baselines.

## Instructions

1. **Inventory access patterns first**: List the top 10 queries with frequency, key shape, and consistency need. The partition key must serve the dominant single-partition queries; everything else is a tradeoff.

2. **Choose a partitioning scheme**:
   - Range: ordered scans, time-series; risk of hot ranges at the edges.
   - Hash: even distribution; range queries become scatter-gather.
   - Composite (e.g. `(tenant_id, created_at)`): often the right answer for SaaS.
   - Geo-partitioning: required for residency and locality.

   ```mermaid
   flowchart LR
     C[Client] --> R[Router / Coordinator]
     R -->|hash(tenant_id)| S1[Shard 1]
     R --> S2[Shard 2]
     R --> S3[Shard 3]
     subgraph EU
       S1
     end
     subgraph US
       S2
     end
     subgraph APAC
       S3
     end
   ```

3. **Use consistent hashing with virtual nodes**: For elastic clusters, map keys via consistent hashing (e.g., 256 vnodes per physical node) so adding or removing a node moves only a small slice of data.

4. **Design against hot keys**: Detect skew (top-K key heatmap). Mitigate by salting (`tenant_id || bucket(0..N)`), per-key write batching, request coalescing, or pulling hot keys into a dedicated cache or shard.

5. **Plan rebalancing and resharding**: Online split / move with throttled background copy + dual writes + cutover. Document expected duration, IO impact, and rollback. Never plan for resharding under fire.

   ```sql
   -- Citus: distribute by tenant; later split a hot shard online
   SELECT create_distributed_table('events', 'tenant_id', shard_count => 64);
   SELECT citus_split_shard_by_split_points(102008, ARRAY['1073741823']);
   ```

6. **Decide consistency per query**: Within a partition, use strong consistency. Across partitions, prefer eventual consistency or scoped distributed transactions (Spanner, CockroachDB) only where the business requires it.

7. **Operate with telemetry and quotas**: Track per-shard QPS, storage, p99 latency; per-tenant token buckets to contain noisy neighbors; alert on skew (max/median ratio > 3) before it becomes an outage.

## Common Pitfalls

| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Auto-increment / monotonic key | All writes hit one shard | UUID v7 or hash bucketing; range-shard with prefix |
| Tenant ID without skew plan | Whales create hot shards and outages | Detect top-K; salt or dedicate shards to whales |
| Cross-shard transactions everywhere | Latency and abort rates spike | Re-model to single-partition writes; use sagas across |
| Resharding under fire | Risky migrations during incidents | Pre-build online split tooling; rehearse quarterly |
| Range queries on hash-partitioned data | Scatter-gather burns CPU | Add secondary index or composite key |
| Ignoring residency | Compliance and legal risk | Geo-partitioned tables; routing by user origin |

## Output Format

Deliver a partitioning design: access-pattern table, chosen key and scheme with rationale, shard count and sizing, hot-key mitigation, rebalancing/resharding runbook, multi-region strategy, consistency matrix per query, and SLOs with monitoring metrics.

## Authoritative References

- [Designing Data-Intensive Applications - Chapter 6: Partitioning](https://dataintensive.net/)
- [Amazon DynamoDB Developer Guide - Partitioning](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/HowItWorks.Partitions.html)
- [Google Spanner whitepaper](https://research.google/pubs/pub39966/)
- [CockroachDB - Multi-region overview](https://www.cockroachlabs.com/docs/stable/multiregion-overview.html)
- [Citus documentation](https://docs.citusdata.com/)
- [Vitess documentation](https://vitess.io/docs/)
- [Consistent Hashing (Karger et al., 1997)](https://dl.acm.org/doi/10.1145/258533.258660)

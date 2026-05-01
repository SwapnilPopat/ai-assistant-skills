---
name: caching-strategy
description: Design layered caching (CDN, edge, service, in-process) with explicit invalidation and stampede protection. Use when latency, cost, or origin load forces a cache plan rather than ad-hoc Redis sprinkling.
---

# Caching Strategy

Caching is denormalized state living closer to the reader. The hard parts are not get/set; they are coherence, invalidation, stampedes, and reasoning about what the system promises when caches are stale or empty.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| CDN / edge | Cloudflare, Fastly, CloudFront, Akamai; cache keys with `Vary` and surrogate keys |
| Edge compute | Cloudflare Workers KV / Cache API, Fastly Compute, Vercel Edge, Akamai EdgeWorkers |
| Distributed cache | Redis 7.4 (Cluster), Valkey 8, KeyDB, DragonflyDB, Memcached 1.6 |
| Local / in-process | Caffeine (Java), Guava, Ristretto (Go), `lru-cache` (Node), MemoryCache (.NET) |
| Read-through clients | Redis client-side caching (RESP3 tracking), Envoy HTTP cache filter |
| HTTP semantics | RFC 9111 caching, ETag / If-None-Match, `Cache-Control: stale-while-revalidate` |
| Observability | Hit/miss/eviction metrics, key-space heatmaps, OTel `cache.hit` attributes |

## When to Use
- p95 latency is dominated by repeated reads of slowly changing data.
- Origin (DB, upstream API) cost or rate limits are a constraint.
- A small set of hot keys serves a large share of traffic.
- Geographic latency requires bringing data near users (CDN/edge).

## Prerequisites
- Read/write ratio and key cardinality known per dataset.
- Acceptable staleness defined per use case (in seconds, with rationale).
- Authoritative source of truth and a reliable invalidation signal (event, change feed, TTL).
- Telemetry to measure hit rate, latency, and stale-served counts.

## Instructions

1. **Tier the cache deliberately**: Browser/CDN for public, cacheable responses; edge KV for personalized but cacheable fragments; distributed cache (Redis) for shared service state; in-process LRU for ultra-hot lookups. Each tier has its own TTL and invalidation rules.

   ```mermaid
   flowchart LR
     B[Browser cache] --> CDN[CDN / Edge]
     CDN --> EDGE[Edge Workers + KV]
     EDGE --> APP[Service]
     APP --> L1[In-proc LRU]
     APP --> L2[Redis Cluster]
     L2 --> DB[(Origin DB)]
   ```

2. **Choose a write pattern per dataset**:
   - Cache-aside: simple, miss path loads + populates; default for most service caches.
   - Read-through / write-through: when a cache library owns coherence.
   - Write-behind: throughput-critical, accept loss-window risk; never for money.

3. **Pick an invalidation strategy**: TTL for simple, change-tolerant data; event-driven invalidation (CDC, domain events, surrogate keys) for stronger freshness; versioned keys (`product:v42:123`) to make stale entries unreachable instead of mutated.

4. **Defend against stampedes**: For hot keys on expiry, use single-flight (request coalescing), probabilistic early refresh (XFetch), `stale-while-revalidate`, or a short lock with a backoff jitter.

   ```ts
   // Pseudocode: probabilistic early recompute (XFetch)
   if (entry && now < entry.expiry - delta * Math.log(Math.random())) {
     return entry.value;
   }
   return singleFlight(key, () => loadAndStore(key));
   ```

5. **Design cache keys carefully**: Include schema version, tenant, locale, and feature-flag variants in the key. Add `Vary` headers for CDN keys. Use surrogate keys (`product-123`, `category-shoes`) for bulk purges.

6. **Never cache secrets or unscoped PII**: Encrypt at rest, segment caches by tenant, set short TTLs on sensitive lookups, audit access.

7. **Operate with SLOs**: Track hit rate (target per dataset), p99 origin latency on miss, stale-serve rate, eviction rate, and memory pressure. Alert on hit-rate cliff (often a sign of mass invalidation or key churn).

## Common Pitfalls

| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| TTL-only invalidation everywhere | Stale data outlasts business tolerance | Add event-driven invalidation or versioned keys for change-sensitive data |
| Cache stampede on hot key | Origin meltdown when key expires | Single-flight, XFetch, or `stale-while-revalidate` |
| Caching authenticated responses at CDN | Cross-user data leakage | Mark `Cache-Control: private`; key by user where unavoidable |
| Mutating cache entry in place | Drift between writers, inconsistent reads | Versioned keys; replace, don't mutate |
| Unbounded growth | OOM, evictions of hot data | Set `maxmemory` + LRU/LFU policy; monitor eviction rate |
| Caching errors | Brief outages turn into long ones | Don't cache 5xx; short negative caches for 404s only |

## Output Format

Deliver a caching plan: dataset table (TTL, key shape, invalidation source, tier), tier diagram, stampede-protection strategy per hot key, security and tenancy rules, operational SLOs and dashboards, runbook for mass invalidation, and a rollback plan.

## Authoritative References

- [RFC 9111 - HTTP Caching](https://www.rfc-editor.org/rfc/rfc9111.html)
- [RFC 5861 - HTTP Cache-Control Extensions for Stale Content](https://www.rfc-editor.org/rfc/rfc5861.html)
- [Redis client-side caching](https://redis.io/docs/manual/client-side-caching/)
- [Cloudflare Cache documentation](https://developers.cloudflare.com/cache/)
- [Fastly caching concepts](https://docs.fastly.com/en/guides/caching-overview)
- [Caffeine - high-performance caching](https://github.com/ben-manes/caffeine/wiki)
- [Probabilistic early expiration (XFetch)](https://en.wikipedia.org/wiki/Cache_stampede#Probabilistic_early_expiration)

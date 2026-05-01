---
name: edge-computing
description: Architect edge computing systems using Cloudflare Workers, Fastly Compute, and AWS Lambda@Edge with appropriate data placement and consistency models. Use when deciding what compute belongs at the edge versus the origin and how state is managed across PoPs.
---

# Edge Computing

Edge compute trades raw capability for proximity. Push only what benefits from low latency, low egress, or per-region policy; keep authoritative state and heavy logic at the origin.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Edge runtimes | Cloudflare Workers, Fastly Compute (Wasm), AWS Lambda@Edge / CloudFront Functions, Vercel Edge, Deno Deploy |
| Wasm platforms | wasmCloud, Spin (Fermyon), Wasmer Edge |
| Edge KV / cache | Workers KV, Fastly KV Store, DynamoDB Global Tables, Upstash Redis Global |
| Edge SQL | Cloudflare D1, Turso (libSQL), Neon read replicas |
| Coordinated state | Cloudflare Durable Objects, Fastly Object Store with single-writer |
| Streaming / queues | Cloudflare Queues, Fastly Pub/Sub, MQTT brokers at edge |
| Observability | OTel-compatible exporters, Cloudflare Logpush, Fastly real-time logs |
| Security | mTLS at edge, JWT/OIDC validation in workers, WAF + Bot Management |

## When to Use
- Latency-sensitive personalization, A/B routing, or auth checks that must happen pre-origin.
- Heavy egress workloads (image/video transformation, AI inference on small models).
- Geo/regulatory routing (GDPR, data residency) decisions.
- Resilience: serve stale or degraded responses when origin is down.

## Prerequisites
- A clear inventory of what data is read vs written at the edge.
- Origin services already containerized or serverless and observable.
- Consistency requirements per data class documented.

## Instructions

### 1. Decide edge vs origin per concern

| Concern | Edge | Origin |
| --- | --- | --- |
| Auth token validation | Yes (JWT verify, rate limit) | Issuance, revocation list |
| Personalization (lightweight) | Yes (cookie -> variant) | Profile store |
| AI inference | Small models (< 50 MB), embeddings | LLMs, training |
| Transactions | No | Yes (single source of truth) |
| Image/video transform | Yes | Asset master |
| Feature flags | Yes (read) | Yes (write, audit) |

### 2. Topology

```mermaid
flowchart LR
  User --> POP[Edge PoP: Worker / Compute@Edge]
  POP -->|cache hit| User
  POP -->|KV read| EdgeKV[(Edge KV / D1)]
  POP -->|miss / write| Origin[Origin Region]
  Origin --> DB[(Authoritative DB)]
  Origin -->|push| EdgeKV
```

### 3. Pick a data placement model

| Model | Consistency | Use case |
| --- | --- | --- |
| Read-only edge KV | Eventual (seconds-minutes) | Config, feature flags, geo lookups |
| Write-through to origin | Strong at origin | Auth, payments |
| Per-key single-writer (Durable Objects) | Strong per key | Chat rooms, game sessions, counters |
| CRDT replicas | Eventual, conflict-free | Collaborative docs, presence |
| Edge SQL (D1 / Turso) | Read-replica per region | Per-region reporting, low-volume writes |

### 4. Implement an edge worker

```javascript
// Cloudflare Worker: auth + personalization + cached origin
export default {
  async fetch(req, env, ctx) {
    const token = req.headers.get('authorization')?.slice(7);
    const claims = await env.JWT.verify(token);
    if (!claims) return new Response('unauthorized', { status: 401 });

    const variant = (await env.FLAGS.get(`exp:${claims.sub}`)) ?? 'A';
    const cacheKey = new Request(`${req.url}#${variant}`, req);
    const cache = caches.default;
    let res = await cache.match(cacheKey);
    if (!res) {
      res = await fetch(req, { cf: { cacheTtl: 60 } });
      ctx.waitUntil(cache.put(cacheKey, res.clone()));
    }
    return res;
  },
};
```

### 5. Manage propagation lag
Edge KV writes are eventually consistent (often 60s globally). For anything user-visible after a write, return the write through the origin path or use Durable Objects so the user reads from the authoritative replica.

### 6. Observability and limits
Workers/Compute@Edge have CPU and memory limits (sub-50ms CPU typical). Export OTel spans with sampling; alert on cold starts, error rate, and KV miss ratio. Budget cost per million requests, not per instance.

### 7. Failure and fallback
Plan for: origin unreachable (serve stale via `stale-while-revalidate`), edge KV stale (accept or fall through to origin), regional PoP outage (Anycast handles, validate with chaos).

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Treating edge KV as a database | Stale reads, lost writes | Origin-authoritative + KV cache only |
| Heavy logic at the edge | CPU limits, cold starts, hard to debug | Push only latency-critical paths |
| No request budget | Surprise bills from chatty workers | Per-request budget + KV read caps |
| Coupling to one vendor's APIs | Lock-in, migration cost | Wasm/WASI + adapter layer |
| Skipping observability | Blind to per-PoP failures | OTel + per-colo dashboards |

## Output Format
- Edge-vs-origin decision matrix per concern.
- Topology diagram with PoP, KV, origin, and replication arrows.
- Data placement table with consistency notes.
- Worker / Compute service code samples and limits cheatsheet.

## Authoritative References
- Cloudflare Workers, Durable Objects, D1, KV documentation.
- Fastly Compute and KV Store guides.
- AWS Lambda@Edge / CloudFront Functions developer guide.
- WASI Preview 2 and wasmCloud documentation.
- "Building Edge Applications" patterns (CNCF Edge WG, 2025).

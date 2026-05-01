---
name: bottleneck-analysis
description: Locate and quantify performance bottlenecks across CPU, memory, IO, network, locks, GC, DB, and downstream calls using USE/RED/Four Golden Signals + flamegraphs + traces. Use when latency, throughput, or saturation deviates from SLOs.
source: self
date_added: 2026-05-01
---

# Bottleneck Analysis

A disciplined method for finding **the** bottleneck (Theory of Constraints applies — there's usually one rate-limiter at a time) and proving it with measurements before you optimize.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Methods | USE (Util/Sat/Errors per resource), RED (Rate/Errors/Duration per service), Four Golden Signals |
| Tracing | OpenTelemetry → Tempo / Jaeger / Honeycomb / Datadog APM |
| Metrics | Prometheus + Grafana, Datadog, New Relic |
| Profiling | async-profiler (Java), pprof (Go), `cargo flamegraph` (Rust), Pyroscope, py-spy, perf, eBPF (Pixie, Parca) |
| Heap | JFR + JOL (Java), heapdump + memray (Python), `pprof heap` (Go), Chrome DevTools (V8) |
| Load gen | k6 0.55, Gatling 3.13, Locust 3 |
| DB | `pg_stat_statements`, `EXPLAIN (ANALYZE, BUFFERS)`, MySQL Performance Schema, AWR/Statspack |

## When to Use

- p95/p99 latency above SLO under target load.
- Throughput plateaus before resource saturation (the wrong resource is saturated).
- Error budget burning during a release.
- Cost-per-request spike — usually a perf tax.
- Pre-launch capacity planning needs proof, not folklore.

## Workflow (top-down then drill-down)

1. **Confirm the symptom** with an SLO breach: "p99 /checkout = 1.4s vs. 600ms SLO at 250 RPS".
2. **Apply RED at the service edge** — find the first service whose p99 exceeds budget.
3. **Apply USE on its host/pod**: `vmstat`, `mpstat`, `iostat`, `pidstat`, `ss -ti`, `nstat`. Find which resource is saturated (or which is not when it should be).
4. **Pull a representative trace** at p99 and at p50 — compare span breakdowns.
5. **Profile** the hot service for 30–60 s under load (CPU + alloc + lock).
6. **Hypothesize one cause** + experiment: change one thing, re-run, compare.
7. **Verify** the SLO is restored and no other resource flipped to bottleneck.
8. **Document** in a perf ADR: hypothesis, evidence, fix, before/after numbers.

## Decision Table — Symptom → Likely Bottleneck

| Symptom | Likely | First check |
| --- | --- | --- |
| CPU saturated, throughput plateau | CPU-bound | flamegraph: hot frames |
| Low CPU, high latency | IO-bound or downstream wait | trace: where is the time spent |
| GC pause spikes | Heap pressure / allocation rate | alloc profile, GC logs, `-Xlog:gc*` |
| Many `EAGAIN`/`EWOULDBLOCK` | Connection / file-descriptor exhaustion | `ulimit -n`, `ss -s` |
| DB CPU > 70% | Missing index or N+1 | `pg_stat_statements` ORDER BY total_time |
| Locks/`pg_locks` queue | Contention / long transactions | identify blocker, shorten tx |
| Tail latency only | Lock fairness, GC, noisy neighbor, slow path | trace + p99-only spans |
| Throughput drops with concurrency | Lock contention / serialization | thread/contention profile |
| Memory grows without releasing | Leak | heap diff over time |
| Network throughput plateau | NIC saturation / TLS CPU | `nstat`, `tcpdump`, `iperf3` |

## Code

### Java async-profiler under load

```bash
java -jar app.jar &
PID=$!
asprof -d 60 -e cpu  -f cpu.html  $PID
asprof -d 60 -e alloc -f alloc.html $PID
asprof -d 60 -e lock  -f lock.html  $PID
```

### Go CPU profile

```bash
curl -s http://app:6060/debug/pprof/profile?seconds=30 -o cpu.pb.gz
go tool pprof -http=: cpu.pb.gz
```

### Postgres top offenders

```sql
SELECT round(total_exec_time::numeric, 0) AS total_ms,
       calls,
       round(mean_exec_time::numeric, 1) AS mean_ms,
       round((100 * shared_blks_hit / NULLIF(shared_blks_hit + shared_blks_read, 0))::numeric, 1) AS hit_pct,
       query
  FROM pg_stat_statements
 WHERE query NOT ILIKE '%pg_stat_%'
 ORDER BY total_exec_time DESC
 LIMIT 20;
```

```sql
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT ... -- the slow one
```

### k6 producing the load + tagging traces

```js
import http from 'k6/http';
export const options = { vus: 200, duration: '5m', thresholds: { 'http_req_duration{group:checkout}': ['p(99)<600'] }};
export default function () {
  const headers = { traceparent: `00-${__ENV.TRACE_ID}-${__VU.toString(16).padStart(16,'0')}-01` };
  http.post(`${__ENV.BASE}/checkout`, JSON.stringify({ sku: 'A' }), { headers, tags: { group: 'checkout' }});
}
```

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Optimizing average latency | SLOs are p95/p99; tail dominates UX |
| Profiling cold path / no load | Profile under realistic load, not idle |
| Two changes per experiment | One variable per run |
| "DB is slow" without `EXPLAIN` | Always show the plan + buffer hit ratio |
| GC blamed for IO waits | Check actual stop-the-world; correlate with latency |
| Local laptop ≠ prod | Run in environment shaped like prod (CPU shares, NIC, DB sizing) |
| Saturation hidden by autoscaling | Pin replicas during the experiment |
| Mocked downstreams | Use realistic latency injection or staging dependencies |

## Output Format (perf ADR-lite)

```
Symptom:    /checkout p99 1.42s @ 250 RPS  (SLO 0.6s)
Hypothesis: N+1 on cart_items in OrderService.assemble()
Evidence:
  - trace: 1.1s in 87 SELECTs to cart_items
  - pg_stat_statements: SELECT ... cart_items WHERE order_id=$1 — 87×/req, 11ms mean
Fix:        single SELECT IN($ids) + index on cart_items(order_id)
After:      p99 312ms @ 250 RPS; DB CPU 38% → 21%; cost/req −34%
Side-checks: no new bottleneck (next is CPU at 600 RPS)
```

## References

- B. Gregg — *Systems Performance* 2e (USE method): <https://www.brendangregg.com/usemethod.html>
- T. Wilkie — RED method: <https://www.weave.works/blog/the-red-method-key-metrics-for-microservices-architecture/>
- Google SRE Book — Four Golden Signals
- async-profiler: <https://github.com/async-profiler/async-profiler>
- pprof: <https://github.com/google/pprof>
- Pyroscope (now Grafana): <https://pyroscope.io/>
- E. Goldratt — *The Goal* (Theory of Constraints)

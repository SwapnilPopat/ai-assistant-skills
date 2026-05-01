---
name: stress-test-plan
description: Plan and execute stress tests that drive the system past its expected peak to find the knee, the failure mode, and the recovery behavior. Use to discover capacity limits and validate graceful degradation.
source: self
date_added: 2026-05-01
---

# Stress Test Plan

Stress testing answers: *"At what load does this break? How does it break? Does it recover?"* — distinct from load (verify SLO at expected peak), spike (sudden surge), and soak (long-term drift).

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Tool | k6 (`ramping-arrival-rate`), Gatling 3.13, Vegeta |
| Profile | Stairstep ramp past expected peak until SLO breach + 30%, then drop |
| Observability | Latency heatmap, RPS achieved vs. offered, error class breakdown, CPU/Mem/heap, queue depth, autoscaler events |
| Defenses | Back-pressure, circuit breakers, bulkheads, shed-load (429), bounded queues |
| Environments | Pre-prod sized like prod; pin replicas (no autoscaling, unless autoscaler is the SUT) |

## When to Use

- Discover the knee (capacity ceiling) before customers do.
- Validate graceful degradation, not graceful collapse.
- Sign off auto-scaling and back-pressure designs.
- Pre-Black-Friday / pre-event "headroom proof".
- Post-architecture-change capacity re-validation.

## Plan Structure

1. **Goal** — find knee, characterize failure mode, validate recovery, OR validate that capacity X is reachable.
2. **Pin or expose autoscaling** — choose deliberately. Pinning isolates app capacity; auto-on validates the autoscaler.
3. **Profile**
   - Stairstep: 0 → 1× → 2× → 3× → ... × baseline at each step held 5 min.
   - Continue past first SLO breach by ~30% to characterize collapse.
   - Drop sharply to baseline; observe recovery time and after-effects.
4. **Failure budget** — declare what's an acceptable failure mode (429/503 yes; 500/timeout no).
5. **Pass criteria** — degradation is *graceful* (latency rises, error class is throttled), recovery within target, no orphaned state, no stuck transactions.
6. **Recovery validation** — after the drop, baseline performance must return within target seconds.
7. **Post-test** — drain DLQ, verify no double-writes, no stuck locks.

## k6 Stairstep Profile

```js
import http from 'k6/http';

export const options = {
  scenarios: {
    stairstep: {
      executor: 'ramping-arrival-rate',
      startRate: 100, timeUnit: '1s',
      preAllocatedVUs: 200, maxVUs: 6000,
      stages: [
        { target:  100, duration: '5m' },  // baseline
        { target:  500, duration: '5m' },
        { target: 1000, duration: '5m' },
        { target: 1500, duration: '5m' },
        { target: 2000, duration: '5m' },
        { target: 2500, duration: '5m' },
        { target: 3000, duration: '5m' },  // expected past knee
        { target:  100, duration: '5m' },  // drop
        { target:  100, duration: '10m'},  // recovery observation
      ],
    },
  },
  thresholds: {
    // Don't fail on 429/503 — those are graceful degradation
    'http_req_failed{kind:5xx_serv}':  ['rate<0.005'],
    'http_req_failed{kind:timeout}':   ['rate<0.001'],
  },
};

export default function () {
  const r = http.get(`${__ENV.BASE}/products`, { timeout: '5s' });
  const tag =
    r.error_code === 1050 ? 'timeout' :
    r.status === 429        ? 'throttle' :
    r.status === 503        ? 'unavail' :
    r.status >= 500         ? '5xx_serv' :
    r.status >= 400         ? '4xx' : 'ok';
  r.tags.kind = tag;
}
```

## What "Knee" Looks Like

- Throughput offered grows; **delivered throughput plateaus** or drops.
- p95/p99 latency hockey-stick.
- Error rate climbs from 0; first as 429/503 (good), then 5xx/timeout (bad).
- Resource saturation: CPU 100%, GC pause climbs, DB connection wait grows.

Identify and report **the first step that breached SLO**, **the step where error class flipped from 429→5xx**, and **the throughput at collapse**.

## Recovery Validation

After dropping back to baseline, confirm within N minutes:

- p99 latency ≤ 110% of pre-test baseline
- Error rate back to baseline
- Queue depth → 0
- DLQ ≤ pre-test
- No stuck/long-running transactions
- Autoscaler returned to steady replica count (if enabled)
- No orphaned reservations / partial state

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Continuous ramp instead of stairstep | Plateaus at each step let you read steady metrics |
| Test stops at first error | Continue past knee to characterize collapse mode |
| 429/503 counted as failure | Those are *good* under stress; budget timeouts and 5xx separately |
| Closed-model VUs | Use open model — closed VUs back off when system slows, hiding saturation |
| No recovery observation | Half the value is "does it come back" |
| Autoscaling on by default | Decide deliberately; otherwise you're testing the autoscaler, not the app |
| Single dependency tested | Stress the slowest downstream too — usually the first to fail |
| No idempotency | After collapse you'll see duplicate writes; idempotency keys protect you |

## Output Format

```
Stress Test: orders-api  stairstep 100→3000 RPS  pinned 12 replicas
SLO breach first at: 1700 RPS (p99 813ms vs. 800 cap)
Knee:                ~1900 RPS  delivered=1880, beyond which delivered drops
Failure mode:        429 rate climbs 2%@1500 → 18%@2500 → 12% 5xx@3000
Resource at knee:    CPU 96%, heap 1.7GB, GC p99 84ms, DB conn wait 48ms
Recovery:            after drop, p99 back to 312ms in 47s; queue drained 92s; no orphaned tx
Defenses observed:   shed-load engaged ✅; circuit on tax-svc opened ✅; retries jittered ✅
Findings:
  - 5xx burst at 3000 RPS comes from order-event publisher backlog (confirm bounded queue size)
  - DB connection wait time grows fast > 1500 RPS — investigate pool size 8 → 12
Recommendation: capacity headroom 1500 RPS at 12 replicas; for 2000 sustained, plan 16 replicas
```

## References

- k6 Stress: <https://grafana.com/docs/k6/latest/testing-guides/test-types/stress-testing/>
- N. Gunther — *Guerrilla Capacity Planning* (USL knee)
- Marc Brooker — *Avoiding overload*: <https://brooker.co.za/blog/2022/02/28/retries.html>
- Google SRE Workbook — Load shedding
- AWS — Throttling best practices

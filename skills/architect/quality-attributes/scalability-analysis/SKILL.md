---
name: scalability-analysis
description: Model capacity and design vertical, horizontal, and functional scaling using USL, autoscaling, and cell-based architectures. Use when growth, spikes, or multi-tenant fan-out threaten current headroom.
---

# Scalability Analysis

Predict where the system breaks before traffic does. Combine math (Little's Law, Universal Scalability Law) with concrete autoscaling and partitioning tactics.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Capacity model | Little's Law, USL (alpha contention, beta coherency) |
| Autoscaling - pods | KEDA 2.15 (event-driven), HPA v2 with custom metrics |
| Autoscaling - nodes | Karpenter 1.x, Cluster Autoscaler |
| Serverless | AWS Lambda SnapStart, Cloud Run, Azure Container Apps |
| Data partitioning | Consistent hashing, range + hash hybrid, Vitess, Citus |
| Async backbone | Kafka 3.8 / Redpanda, NATS JetStream, SQS FIFO |
| Caching | Redis 7.4, Memcached, CDN at edge (Fastly, CloudFront) |
| Load testing | k6 0.55, Gatling 3.13, Locust |
| Cell architecture | AWS Well-Architected cell-based reference |

## When to Use
- Forecasted growth >2x within 12 months.
- Predictable spikes (Black Friday, broadcast events).
- Multi-tenant noisy-neighbor incidents.
- p99 degrades non-linearly as load increases.

## Prerequisites
- Baseline RPS, concurrency, and resource usage from production telemetry.
- SLOs defining acceptable latency and error rate.
- Cost ceiling per unit of work (links to FinOps).

## Instructions

### 1. Establish the workload model
For each critical path: arrival rate (lambda), service time (S), concurrency (N), think time. Apply Little's Law: `L = lambda * W`.

### 2. Fit the Universal Scalability Law
```
C(N) = N / (1 + alpha*(N-1) + beta*N*(N-1))
```
Run 5-7 load levels, fit alpha (contention) and beta (coherency) with `usl4j` or Python `scipy.optimize`. The peak N* shows where adding capacity hurts.

```mermaid
graph LR
  L[Linear] -->|alpha=0,beta=0| Ideal
  C[Contention] -->|alpha>0| Plateau
  Co[Coherency] -->|beta>0| Retrograde
```

### 3. Choose scaling axes (AKF cube)
- X: clone (stateless replicas).
- Y: functional decomposition (split by capability).
- Z: data partition (shard by tenant, geo, hash).

### 4. Configure event-driven autoscaling
```yaml
# KEDA ScaledObject driven by Kafka lag
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata: { name: orders-consumer }
spec:
  scaleTargetRef: { name: orders-consumer }
  minReplicaCount: 3
  maxReplicaCount: 200
  pollingInterval: 15
  cooldownPeriod: 120
  triggers:
    - type: kafka
      metadata:
        bootstrapServers: kafka:9092
        consumerGroup: orders
        topic: orders.v1
        lagThreshold: "500"
```

### 5. Partition state and isolate blast radius
- Pick a shard key with even distribution and rare cross-shard joins.
- Adopt cell-based architecture: shard customers across independent cells; route at the edge; cap blast radius per cell.

```mermaid
flowchart LR
  R[Edge Router] --> C1[Cell us-1a]
  R --> C2[Cell us-1b]
  R --> C3[Cell us-1c]
  C1 --> S1[(Shards 0-31)]
  C2 --> S2[(Shards 32-63)]
  C3 --> S3[(Shards 64-95)]
```

### 6. Validate with realistic load
```js
// k6 - ramp to predicted peak, hold, soak
import http from 'k6/http';
export const options = {
  scenarios: {
    ramp: { executor: 'ramping-arrival-rate', startRate: 100, timeUnit: '1s',
            preAllocatedVUs: 500, stages: [
              { target: 2000, duration: '5m' },
              { target: 5000, duration: '10m' },
              { target: 5000, duration: '30m' } ] }
  },
  thresholds: { http_req_duration: ['p(99)<300'], http_req_failed: ['rate<0.001'] }
};
export default () => http.get('https://api.acme.io/v1/checkout');
```

### 7. Plan for backpressure and shedding
- Bounded queues, timeouts shorter than upstream.
- Token-bucket admission control at the edge.
- Graceful degradation (read-only mode, cached responses).

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Average latency planning | Hides p99 cliff | Plan against p99 + tail amplification |
| Scaling stateless without backend | DB becomes the bottleneck | Model the entire path, not just app tier |
| Hot shard from skewed key | One partition saturates | Composite key, salting, dynamic resharding |
| HPA on CPU only | Misses queue depth and lag | Use KEDA with event metrics |
| No load shedding | Cascading failure under overload | Admission control + circuit breakers |

## Output Format
- `docs/capacity/<service>-model.md` with USL fit and N*
- Load-test scripts in `tests/load/` and CI gating
- ADR for sharding key and cell topology
- Autoscaler manifests in `deploy/`
- Runbook: shed/degrade/failover playbooks

## Authoritative References
- [Universal Scalability Law - Neil Gunther](https://www.perfdynamics.com/Manifesto/USLscalability.html)
- [AWS Well-Architected: Reliability and cell-based architecture](https://docs.aws.amazon.com/wellarchitected/latest/reliability-pillar/welcome.html)
- [KEDA Documentation](https://keda.sh/docs/)
- [Karpenter](https://karpenter.sh/)
- [Google SRE Workbook - Managing Load](https://sre.google/workbook/managing-load/)

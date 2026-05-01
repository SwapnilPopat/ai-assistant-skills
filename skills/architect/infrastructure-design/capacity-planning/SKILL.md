---
name: capacity-planning
description: Plan capacity using utilization, latency, and request-based models with predictive autoscaling and headroom budgets. Use when sizing new services, preparing for peak events, or controlling spend on over-provisioned fleets.
---

# Capacity Planning

Capacity planning is forecasting + headroom + autoscaling, not picking instance sizes by gut feel. Tie capacity to SLOs and demand drivers; let autoscalers do the minute-to-minute work.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Forecasting | Prophet, NeuralProphet, AWS Forecast, Azure ML, BigQuery ML |
| Predictive autoscaling | AWS Predictive Scaling, GKE Autopilot, KEDA + Prometheus, Karpenter |
| Load testing | k6 1.0, Locust, Gatling, Artillery, AWS Distributed Load Testing |
| Profiling | Pyroscope / Grafana Profiles, Pixie, eBPF (Parca) |
| Cost modeling | OpenCost, Kubecost, AWS Cost Explorer, FOCUS reports |
| SLO tooling | Sloth, Pyrra, Nobl9, Datadog SLOs |

## When to Use
- New service launch or major feature with traffic uncertainty.
- Preparing for known peaks (Black Friday, product launch, fiscal close).
- Cost reviews showing low utilization or noisy-neighbor saturation.
- Latency SLO breaches under normal load.

## Prerequisites
- SLOs (latency, availability) per service.
- Historical traffic and resource metrics (>= 90 days ideal).
- A demand driver model (DAU, orders/sec, msgs/sec).

## Instructions

### 1. Pick a capacity model

| Model | Use when | Output |
| --- | --- | --- |
| Utilization-based | Stateless CPU-bound | Target CPU %, headroom % |
| Latency-based | Latency SLO is binding | RPS at p99 SLO breach |
| Request-based (Little's Law) | Queue or worker pools | concurrency = arrival_rate * service_time |
| Resource per unit-of-work | Per-tenant or per-order | cores per 1k orders/min |

Little's Law: $L = \lambda W$ where $L$ is concurrency, $\lambda$ arrival rate, $W$ mean service time.

### 2. Establish per-pod capacity via load test
Ramp k6 until p99 latency hits SLO; that RPS is your single-pod ceiling. Apply 30-50% headroom for bursts and GC pauses.

```javascript
import http from 'k6/http';
export const options = {
  stages: [
    { duration: '5m', target: 50 },
    { duration: '10m', target: 200 },
    { duration: '5m', target: 500 },
  ],
  thresholds: { http_req_duration: ['p(99)<300'] },
};
export default () => http.post('https://svc/api/order', JSON.stringify({sku:'A'}));
```

### 3. Forecast demand
Combine seasonal baseline (Prophet) with business signals (campaigns, releases). Output P50 and P95 demand curves; plan to P95 plus headroom.

### 4. Set autoscaling ceilings and floors

```mermaid
flowchart LR
  Forecast[Forecast P95 RPS] --> Pods[Required pods = RPS / pod_capacity / 0.7]
  Pods --> HPA[HPA min/max]
  HPA --> Karpenter[Node provisioning]
  Karpenter --> Cost[Cost + carbon]
```

`min` covers baseline; `max` covers P99 demand + safety. Predictive scaling pre-warms before known peaks.

### 5. Reserve headroom budgets
Per cluster: keep 20-30% schedulable headroom for AZ failure + bursts. Per service: 30% above forecast P95. Validate with chaos drills.

### 6. Cost vs latency trade-offs
Quantify cost per 1k requests at each headroom setting. Present options to product: "10ms p99 improvement = +18% cost". Decide deliberately.

### 7. Re-plan quarterly
Demand drifts. Re-run forecasts, update unit economics, retire over-provisioned reservations, refresh load test baselines.

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| CPU target only | Ignores latency cliffs, IO waits | Latency- or RPS-based scaling |
| No headroom | First spike causes outage | 20-30% cluster + service buffer |
| Static forecasts | Drift over months | Quarterly re-forecast, anomaly alerts |
| Load test once | Stale ceilings as code changes | Nightly perf test in CI |
| Reservations without governance | Locked-in waste | Tag-based reservation strategy + monthly review |

## Output Format
- Capacity model per tier-0 service (RPS/pod, headroom, min/max).
- Forecast chart (P50/P95) for next 90 days.
- Autoscaling configs (HPA/KEDA/Karpenter) with rationale.
- Cost-vs-latency trade-off table for stakeholders.

## Authoritative References
- Google SRE Workbook: "Capacity Planning" and "Load Balancing".
- AWS Predictive Scaling and Compute Optimizer docs.
- "Systems Performance" 2nd ed, Brendan Gregg.
- FinOps Foundation: Unit Economics framework.
- KEDA, Karpenter docs.

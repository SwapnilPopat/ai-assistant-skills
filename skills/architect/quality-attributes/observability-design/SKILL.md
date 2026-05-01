---
name: observability-design
description: "Architect observability with OpenTelemetry, exemplars, profiling, and SLO-driven alerting. Use when designing telemetry for a new system or fixing alert fatigue and unknown unknowns."
---

# Observability Design

Logs, metrics, traces, and profiles must be designed up front, correlated by IDs, and driven by SLOs. Without this, MTTR is luck and on-call burns out.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Standard | OpenTelemetry 1.x (signals + semconv stable) |
| Metrics | Prometheus 3, native histograms, exemplars |
| Tracing | OTel SDK -> Collector -> Tempo / Jaeger 2 / vendor |
| Logs | Structured JSON, OTel Logs API, Loki / vendor |
| Profiling | eBPF: Parca, Pixie; userland: Pyroscope |
| Dashboards | Grafana 11 with SLO panels |
| Alerting | SLO burn-rate (multi-window multi-burn-rate) |
| Pipeline | OTel Collector with tail-based sampling, PII redaction |
| Standards | OTel Semantic Conventions 1.30+, Google SRE |

## When to Use
- New service or major refactor.
- Frequent unknown-unknown incidents or noisy alerts.
- Migrating from vendor-specific APIs to portable telemetry.
- SLOs cannot be computed reliably from existing data.

## Prerequisites
- Service catalog with ownership.
- Defined SLIs/SLOs (see slo-error-budgets).
- Cardinality and retention budgets agreed with FinOps.

## Instructions

### 1. Choose the signal set per use case
```mermaid
flowchart LR
  M[Metrics: SLI, RED, USE] --> A[Alert]
  T[Traces: causality, latency] --> A
  L[Logs: events, errors] --> A
  P[Profiles: CPU/mem hotspots] --> A
  M -. exemplar .-> T
  L -. trace_id .-> T
```

### 2. Instrument with OpenTelemetry
```python
# Python OTel - HTTP + DB autoinstrumentation, manual spans for domain
from opentelemetry import trace, metrics
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
from opentelemetry.instrumentation.psycopg import PsycopgInstrumentor

tracer = trace.get_tracer("checkout")
meter  = metrics.get_meter("checkout")
orders = meter.create_counter("checkout.orders.total",
                              description="Orders accepted")

FastAPIInstrumentor().instrument_app(app)
PsycopgInstrumentor().instrument()

@app.post("/checkout")
def checkout(req):
    with tracer.start_as_current_span("checkout.process",
        attributes={"order.tier": req.tier, "tenant.id": req.tenant}):
        result = service.place(req)
        orders.add(1, {"tier": req.tier, "status": result.status})
        return result
```

### 3. Configure the OTel Collector
```yaml
# collector pipeline: redact, tail-sample, fan out
receivers:
  otlp: { protocols: { grpc: {}, http: {} } }
processors:
  attributes/redact:
    actions: [{ key: http.request.header.authorization, action: delete }]
  tail_sampling:
    decision_wait: 10s
    policies:
      - { name: errors,    type: status_code, status_code: { status_codes: [ERROR] } }
      - { name: slow,      type: latency,     latency: { threshold_ms: 500 } }
      - { name: baseline,  type: probabilistic, probabilistic: { sampling_percentage: 5 } }
exporters:
  prometheusremotewrite: { endpoint: https://prom/api/v1/write }
  otlp/tempo:            { endpoint: tempo:4317 }
  loki:                  { endpoint: http://loki:3100/loki/api/v1/push }
service:
  pipelines:
    traces:  { receivers: [otlp], processors: [attributes/redact, tail_sampling], exporters: [otlp/tempo] }
    metrics: { receivers: [otlp], exporters: [prometheusremotewrite] }
    logs:    { receivers: [otlp], processors: [attributes/redact], exporters: [loki] }
```

### 4. Wire metrics to traces with exemplars
Native histograms emit exemplars containing `trace_id`. From a slow Grafana panel, jump to the exact trace.

### 5. Add profiling (eBPF) as the fourth pillar
- Cluster-wide CPU/memory flame graphs without code changes (Parca/Pixie).
- Attach `service.name` and `trace_id` labels for correlation.

### 6. Drive alerts from SLOs, not symptoms
Use multi-window multi-burn-rate (see slo-error-budgets skill). Page only when error budget burns fast enough to matter.

### 7. Govern cost and cardinality
- Cap label cardinality (no high-cardinality user IDs in metrics).
- Tail-sample traces; head-sample only as fallback.
- Tier log retention by signal value (audit > app > debug).

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Vendor-locked SDKs | Cannot switch backends or correlate | Standardize on OTel SDK + Collector |
| High-cardinality labels | Prometheus OOM, $$$ | Bucket / hash IDs, enforce limits |
| Logging what should be a metric | Slow queries, noisy alerts | Counter/histogram first, log on error |
| Symptom alerts (CPU > 80%) | Alert fatigue, no user impact | SLO burn-rate alerts |
| No correlation IDs | Cross-service forensics impossible | Propagate W3C traceparent everywhere |

## Output Format
- `docs/observability/signals-<service>.md` (SLIs, dashboards, runbook links)
- `otel-collector.yaml` per environment
- Grafana dashboards as code (Jsonnet/Grafonnet)
- Alert rules in repo with SLO links
- ADR for sampling and retention policy

## Authoritative References
- [OpenTelemetry Specification](https://opentelemetry.io/docs/specs/otel/)
- [OTel Semantic Conventions](https://opentelemetry.io/docs/specs/semconv/)
- [Prometheus Native Histograms](https://prometheus.io/docs/specs/native_histograms/)
- [Google SRE Workbook - Alerting on SLOs](https://sre.google/workbook/alerting-on-slos/)
- [Parca - Continuous Profiling](https://www.parca.dev/)
- [Pixie - eBPF Observability](https://px.dev/)

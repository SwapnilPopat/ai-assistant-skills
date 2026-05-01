---
name: observability
description: Instrument services with OpenTelemetry for unified logs, metrics, and traces; define SLIs/SLOs/error budgets; design dashboards and alerts that page on user impact, not noise. Use when adopting observability or fixing alert fatigue and blind spots.
source: self
date_added: 2026-04-30
---

# Observability

Make systems explainable in production. Instrument once with OpenTelemetry, ship to any backend, and alert on user-visible symptoms.

## When to Use

- Greenfield service needing instrumentation.
- Migrating from vendor-locked SDKs (Datadog/New Relic agents) to OpenTelemetry.
- Defining SLIs/SLOs and an alerting policy.
- Triaging alert fatigue, missing signals, or unexplainable incidents.

## Pillars (and a fourth)

1. **Logs** — structured, leveled, sampled. Truth for "what happened".
2. **Metrics** — low-cardinality time series. Truth for "how much, how often, how fast".
3. **Traces** — request-scoped causal graph. Truth for "where time was spent".
4. **Profiles** — continuous CPU/heap profiling (Pyroscope, Parca, Datadog). Truth for "which code".

Plus **events** (deployments, feature flag flips) as overlays on dashboards.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Instrumentation | **OpenTelemetry SDK** (auto + manual) for the language |
| Collector | OpenTelemetry Collector (gateway pattern) |
| Logs backend | Loki, Elastic, OpenSearch, or vendor (Datadog, Splunk) |
| Metrics backend | Prometheus + Grafana, Mimir, or vendor |
| Traces backend | Tempo, Jaeger, Honeycomb, Datadog APM |
| Profiles | Pyroscope / Grafana Profiles or vendor |
| Dashboards | Grafana (or vendor) — versioned in git (Grafonnet/Terraform/JSON) |
| Alerting | Alertmanager / vendor; routed to PagerDuty/OpsGenie |

## Instrumentation Rules

- **OTel everywhere.** Use auto-instrumentation first; add manual spans for business operations (`order.checkout`, `payment.capture`) and key external calls.
- **Resource attributes** set once: `service.name`, `service.version`, `deployment.environment`, `service.instance.id`.
- **Trace context propagated** across HTTP, gRPC, and message brokers (W3C `traceparent` + `baggage`).
- **Correlation**: log records include `trace_id` and `span_id` so logs join traces.
- **Sampling**: tail-based at the collector for high-volume services (sample errors and slow traces at 100%, baseline at 1-10%).
- **Cardinality discipline**: never put `user_id`, `request_id`, or unbounded values in metric labels. Those belong on traces/logs.

## Logging

- Structured JSON in non-local; one log = one event with consistent keys (`ts`, `level`, `msg`, `trace_id`, `service`, `env`).
- Levels: `ERROR` (paging-worthy class only), `WARN` (anomaly), `INFO` (state changes), `DEBUG` (off in prod by default, toggled per request).
- Don't log on every request twice; emit once per request with relevant fields.
- **Redact PII/secrets** in the SDK or collector — never trust callers.
- Set retention by tier (hot 7-14d, warm 30-90d, cold/archive longer).

## Metrics

- Follow **RED** for request-driven services: Rate, Errors, Duration.
- Follow **USE** for resources: Utilization, Saturation, Errors.
- Histograms with explicit buckets (or exponential histograms in OTel) for latency — never just averages.
- Naming: `service_event_unit` (e.g., `http_server_request_duration_seconds`).
- Keep total active series per service bounded; review monthly.

## Traces

- Span every external call (DB, cache, HTTP, queue) and every business operation.
- Span attributes follow OTel semantic conventions (`http.request.method`, `db.system`, `messaging.system`).
- Errors marked with `Status = ERROR` and `exception.*` attributes.
- Use baggage for cross-cutting context (tenant id, plan tier) sparingly.
- Keep span count per request reasonable (< a few hundred); avoid spans inside hot loops.

## SLIs, SLOs, Error Budgets

- **SLI**: a metric of user-visible reliability (success rate, latency, freshness).
- **SLO**: target over a window (e.g., 99.9% of `POST /checkout` succeed in 30 days).
- **Error budget** = 1 - SLO. Spend it on releases, experiments; freeze when exhausted.
- 3-5 SLOs per service, owned by the team. Review monthly.
- Alert on **burn rate** of the budget (multi-window, multi-burn-rate), not raw thresholds.

## Alerting Policy

- **Page only on user-visible symptoms** (SLO burn, customer-facing errors, queue lag past SLA).
- Every paging alert has: a runbook link, an owner, severity, expected MTTR.
- **Ticket-level** alerts for trends (capacity at 70%, error rate trending).
- **Multi-window burn-rate** alerts (e.g., 1h@14.4x and 6h@6x for fast/slow burn) reduce noise.
- Suppress flapping; group by service+symptom; honor maintenance windows.
- Conduct alert reviews monthly: delete or tune any alert that didn't lead to action.

## Dashboards

- One **service dashboard** per service: overview row (RED), dependencies, deployments overlay, top errors, top slow endpoints.
- One **SLO dashboard** showing each SLO + burn.
- Store dashboards as code; review like any other PR.
- Avoid the wall-of-30-graphs dashboard nobody can scan in 10 seconds.

## Anti-Patterns

- Vendor-specific SDKs everywhere; lock-in and inconsistent semantics.
- High-cardinality labels (`user_id`, `request_id`, full URL paths).
- Averaging latency; ignoring p95/p99.
- Alerting on CPU > 80% with no link to user impact.
- "Log everything" with no schema, no redaction, no retention policy.
- Trace sampling done in the SDK only — losing all errors when something breaks at scale.
- Dashboards built per incident and never deleted.
- SLOs nobody owns or reviews.

## Workflow for a New Service

1. Add OTel SDK + auto-instrumentation; set resource attributes.
2. Run a Collector (sidecar or gateway) with redaction + tail sampling.
3. Define 3 SLIs (latency, availability, correctness) and target SLOs.
4. Build the service dashboard (RED + dependencies + deployments).
5. Configure burn-rate alerts wired to on-call with a runbook.
6. Verify trace -> log -> metric correlation works for one canonical request.
7. Review SLOs and alerts monthly; prune ruthlessly.

## References

- Google SRE Book + Workbook (chapters on SLOs, alerting, monitoring)
- OpenTelemetry docs and semantic conventions
- The USE Method (Brendan Gregg); The RED Method (Tom Wilkie)
- "Observability Engineering" (Majors, Fong-Jones, Miranda)

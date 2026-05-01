---
name: sustainability-design
description: Design green software architectures using the SCI metric, carbon-aware scheduling, energy-proportional design, and hardware efficiency. Use when sustainability is a stated quality attribute or disclosure requirement.
---

# Sustainability Design

Sustainability is an architectural quality attribute. Measure with the Software Carbon Intensity (SCI) spec, design for energy proportionality, schedule with carbon awareness, and prefer efficient hardware.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Standard | Green Software Foundation SCI Specification (ISO/IEC 21031:2024) |
| Principles | GSF Principles of Green Software, CNCF TAG-Env Sustainability whitepaper |
| Carbon data | WattTime, Electricity Maps, ENTSO-E, cloud carbon APIs |
| Carbon-aware compute | GSF Carbon Aware SDK, cloud carbon-aware schedulers |
| Cloud reporting | AWS Customer Carbon Footprint Tool, Azure Emissions Impact Dashboard, GCP Carbon Footprint, Cloud Carbon Footprint (open) |
| Energy telemetry | Kepler (eBPF), Scaphandre, RAPL, IPMI |
| Hardware efficiency | ARM Graviton4, Ampere, AMD Genoa-X, NVIDIA Grace, FPGA/ASIC for inference |
| Frameworks | Web Sustainability Guidelines 1.0 (W3C), SDIA Roadmap |

## When to Use
- Sustainability is a stated NFR or regulatory disclosure (CSRD, SEC climate rules).
- Designing batch/AI workloads that can shift in time or location.
- Selecting region, instance family, or accelerator.
- Procurement requires SCI per transaction.

## Prerequisites
- Energy or carbon telemetry from infra (cloud API or Kepler).
- Workload telemetry: CPU/GPU utilization, throughput, requests served.
- Defined functional unit (per request, per training run, per user).

## Instructions

### 1. Compute SCI per functional unit
```
SCI = ((E * I) + M) / R
  E = energy consumed (kWh)
  I = location-based marginal carbon intensity (gCO2eq/kWh)
  M = embodied emissions amortized over use
  R = functional unit (e.g., 1k requests, 1 inference, 1 user-session)
```

### 2. Apply the eight green software principles
| Principle | Architectural action |
| --- | --- |
| Carbon efficiency | Track SCI; reject changes that worsen it without justification |
| Energy efficiency | Profile + optimize hot paths; remove idle replicas |
| Carbon awareness | Shift batch jobs to low-intensity windows/regions |
| Hardware efficiency | Use ARM/accelerators; share GPUs with MIG |
| Measurement | Telemetry per workload + per region |
| Climate commitments | Align targets to SBTi 1.5C pathway |
| Networking | Edge cache, compress, reduce payloads |
| Demand shaping | Eco-mode UX, lower-fidelity defaults |

### 3. Architect carbon-aware scheduling
```mermaid
flowchart LR
  J[Batch job] --> S[Scheduler]
  S --> CAS[Carbon Aware SDK]
  CAS -- forecast --> WT[WattTime/EM]
  S -->|low gCO2 window| R1[Region us-west-2]
  S -->|high gCO2 window| Q[Defer to next window]
```

```csharp
// .NET Carbon Aware SDK - choose lowest-intensity window
var aware = serviceProvider.GetRequiredService<ICarbonAwareAggregator>();
var best = await aware.GetBestEmissionsDataAsync(new CarbonAwareParameters {
    MultipleLocations = new[] { "useast1", "uswest2", "europewest1" },
    Start = DateTimeOffset.UtcNow,
    End   = DateTimeOffset.UtcNow.AddHours(6)
});
scheduler.RunAt(best.Time, best.Location, jobId);
```

### 4. Make services energy-proportional
- Scale-to-zero for idle services (Knative, Cloud Run, Lambda).
- Karpenter consolidation + spot for batch.
- Right-size pods; avoid reserved-but-idle GPU.

### 5. Measure with eBPF energy telemetry
```yaml
# Kepler exposes per-pod energy via Prometheus
apiVersion: apps/v1
kind: DaemonSet
metadata: { name: kepler, namespace: kepler }
spec:
  template:
    spec:
      hostPID: true
      containers:
        - name: kepler
          image: quay.io/sustainable_computing_io/kepler:latest
          securityContext: { privileged: true }
          ports: [{ containerPort: 9102, name: metrics }]
```
Sample query:
```
sum by (pod) (rate(kepler_container_joules_total[5m])) * on() group_left()
  avg_over_time(grid_carbon_intensity_g_per_kwh[5m]) / 3.6e6
```

### 6. Design data and AI for low carbon
- Train in low-intensity regions; checkpoint to migrate.
- Distill or quantize models; cache prompts/responses.
- Prefer batch inference; choose smallest model that meets quality.
- Tier storage; expire derived data; compress at rest.

### 7. Govern and disclose
- SCI in the service scorecard alongside SLOs.
- Regression gate: PR fails if SCI worsens by >5% without ADR.
- Annual disclosure aligned with CSRD / SEC requirements; methodology documented.

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Average vs. marginal carbon | Decisions optimize the wrong signal | Use marginal (WattTime) for shifting choices |
| Counting offsets in SCI | SCI explicitly excludes offsets | Reduce first; report offsets separately |
| Always-on overprovisioned services | Idle energy dominates | Scale-to-zero, consolidation |
| Region picked only by price | May increase carbon | Multi-objective: cost+carbon+latency ADR |
| GPU pinned but underutilized | Worst $/gCO2 in the fleet | MIG, batching, autoscale, shutdown idle |

## Output Format
- `docs/sustainability/sci-<service>.md` with method and result
- Kepler/Prometheus dashboards as code
- Carbon-aware scheduler config and policies
- ADR for region/instance/accelerator selection
- Annual sustainability report (methodology + figures)

## Authoritative References
- [GSF Software Carbon Intensity Spec](https://sci.greensoftware.foundation/)
- [Principles of Green Software](https://principles.green/)
- [Carbon Aware SDK](https://github.com/Green-Software-Foundation/carbon-aware-sdk)
- [Cloud Carbon Footprint](https://www.cloudcarbonfootprint.org/)
- [Kepler - Kubernetes-based Efficient Power Level Exporter](https://sustainable-computing.io/)
- [CNCF TAG-Env Sustainability Whitepaper](https://tag-env-sustainability.cncf.io/)
- [W3C Web Sustainability Guidelines 1.0](https://www.w3.org/TR/web-sustainability-guidelines/)

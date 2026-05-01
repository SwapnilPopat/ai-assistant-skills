---
name: container-orchestration
description: Design Kubernetes 1.32+ platforms with Karpenter, KEDA, Gateway API, and pod-level security. Use when standing up a new cluster, hardening an existing one, or right-sizing capacity and autoscaling.
---

# Container Orchestration

A Kubernetes platform succeeds when developers ship without filing tickets and the platform team sleeps through the night. Get autoscaling, networking, and security right before piling on features.

## Stack Baseline (2026)
| Concern | Recommended |
| --- | --- |
| Kubernetes | 1.32+ (LTS-aware), EKS / AKS / GKE / Azure Local |
| Node autoscaling | Karpenter (multi-cloud), Cluster Autoscaler fallback |
| Workload autoscaling | KEDA 2.16, HPA v2 with custom metrics, VPA in Recommend mode |
| Networking | Cilium 1.16 (eBPF), Gateway API v1.2 |
| Service mesh | Istio ambient or Linkerd 2.16 |
| Policy | Kyverno 1.13, OPA Gatekeeper, Pod Security Admission baseline/restricted |
| Supply chain | Sigstore cosign, SLSA v1.1, Trivy / Grype |
| Observability | OpenTelemetry, Prometheus, Loki, Tempo, Pixie |

## When to Use
- Building a new platform or migrating off legacy CA + sidecars.
- Cost overruns from over-provisioned nodes or noisy neighbors.
- Compliance pushing for pod-level isolation and signed images.
- Scaling beyond ~500 nodes or 10k pods per cluster.

## Prerequisites
- Cloud account/landing zone (see `cloud-architecture`).
- Network topology with non-overlapping pod/service CIDRs.
- A platform team that owns the cluster lifecycle.

## Instructions

### 1. Cluster topology

```mermaid
flowchart TB
  CP[Managed Control Plane]
  CP --> Sys[System NodePool: small, on-demand]
  CP --> Karpenter[Karpenter]
  Karpenter --> Spot[Spot NodePool: bursty]
  Karpenter --> OD[On-Demand NodePool: stateful]
  Karpenter --> GPU[GPU NodePool: AI inference]
```

One cluster per environment per region; avoid the "one giant cluster" anti-pattern beyond ~1000 nodes.

### 2. Node provisioning with Karpenter

```yaml
apiVersion: karpenter.sh/v1
kind: NodePool
metadata: { name: default }
spec:
  template:
    spec:
      requirements:
        - { key: karpenter.k8s.aws/instance-category, operator: In, values: [c, m, r] }
        - { key: karpenter.sh/capacity-type,         operator: In, values: [spot, on-demand] }
        - { key: kubernetes.io/arch,                 operator: In, values: [amd64, arm64] }
      expireAfter: 720h
  disruption:
    consolidationPolicy: WhenEmptyOrUnderutilized
    consolidateAfter: 30s
```

### 3. Workload autoscaling with KEDA
Scale on real demand: queue depth, Kafka lag, HTTP RPS, custom Prometheus. HPA alone misses event-driven workloads.

```yaml
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
spec:
  scaleTargetRef: { name: order-worker }
  minReplicaCount: 2
  maxReplicaCount: 200
  triggers:
    - type: kafka
      metadata: { bootstrapServers: kafka:9092, consumerGroup: orders, topic: orders, lagThreshold: "100" }
```

### 4. Networking with Gateway API + Cilium
Replace Ingress with Gateway API for typed routing, cross-namespace refs, and traffic policies. Use Cilium NetworkPolicy with identity-based rules.

### 5. Security baseline
- Pod Security Admission `restricted` by default; `baseline` only with justification.
- Kyverno policies: require signed images (cosign), drop ALL caps, no host mounts, runAsNonRoot.
- Workload identity (IRSA / Workload Identity / Azure Workload Identity), no static cloud creds.
- Image scanning gate in CI; admission controller blocks unsigned/critical-CVE images.

### 6. Multi-tenancy model
Soft (namespaces + RBAC + NetPol + ResourceQuota) for trusted teams. Hard (vCluster, Capsule, separate clusters) for untrusted or regulated tenants.

### 7. Observability and SLOs
OTel collector as DaemonSet; ship metrics+traces+logs to backends. Define cluster SLOs (API server p99, scheduler latency, node ready time) and alert on burn rate.

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| One giant cluster | Blast radius, upgrade risk | Cluster per env/region, fleet management |
| Sidecar everywhere | CPU tax, upgrade pain | Istio ambient or selective sidecars |
| HPA on CPU only | Misses queue/IO bound work | KEDA with domain metrics |
| Privileged pods | Trivial node escape | PSA restricted + Kyverno + runtime (Falco/Tetragon) |
| Untested cluster upgrades | Production outage | Blue/green clusters with workload migration |

## Output Format
- Cluster topology diagram and node pool table.
- Karpenter NodePool, KEDA ScaledObject, and Gateway samples.
- Policy bundle (Kyverno/Gatekeeper) with rationale.
- SLO dashboard and upgrade runbook.

## Authoritative References
- Kubernetes 1.32 release notes; Gateway API v1.2.
- Karpenter and KEDA documentation.
- Cilium 1.16 docs; Istio ambient mesh.
- CNCF Cloud Native Trail Map; CIS Kubernetes Benchmark v1.10.
- Sigstore / SLSA v1.1 supply chain guidance.

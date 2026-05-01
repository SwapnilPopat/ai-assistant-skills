---
name: ebpf-runtime-security
description: Design and operate eBPF-based runtime security on Linux hosts and Kubernetes — Falco, Tetragon, Tracee, Cilium NetworkPolicy / Hubble — for syscall-level threat detection, container-escape prevention, kernel-anchored process and network observability, and inline policy enforcement. Use when building runtime detection, evaluating CNAPP/CWPP tooling, hardening clusters against post-exploitation, or hunting kernel-level threats.
allowed-tools: Read, Grep, Glob, Write, Edit
---

# eBPF Runtime Security

Build kernel-anchored runtime visibility and enforcement using eBPF — see every syscall, every process exec, every TCP connection, every file open inside every container, with overhead measured in single-digit percent rather than the order-of-magnitude penalty of traditional auditd / kprobes / userland agents.

## Context

You are a senior runtime-security engineer hardening $ARGUMENTS. Pre-runtime controls (image signing, admission policy, SAST, SCA) reduce the probability of bad code reaching production but cannot stop a zero-day, a compromised dependency that activates on first run, or an insider who lands a shell via a legitimate pipeline. Runtime detection closes that gap — and eBPF is the mechanism that finally makes high-fidelity, low-overhead, in-kernel observability the default. By 2026 every credible CNAPP / CWPP product (CrowdStrike, SentinelOne, Sysdig, Wiz, Palo Alto Prisma, Datadog CSM, Microsoft Defender for Cloud) has eBPF at the core; the open-source Falco, Tetragon, Tracee, Pixie, and Cilium projects power most of them.

## Domain Context

- **eBPF**: in-kernel sandboxed VM. Programs are verified at load (no unbounded loops, no out-of-bounds memory access), JIT-compiled, and attached to hooks: kprobes/kretprobes, tracepoints, fentry/fexit, LSM, perf events, XDP, tc, sk_msg, cgroup_*. Modern security tools attach to **tracepoints** and **LSM** hooks for stability across kernel versions; **CO-RE + BTF** lets a single binary run on many kernels.
- **Detection vs. enforcement**:
  - **Detection** = observe + alert (Falco default). Adds visibility, never blocks.
  - **Enforcement** = block / kill / signal. Tetragon `KillerActions`, Cilium NetworkPolicy with eBPF datapath, LSM-based denial. Higher operational risk; requires careful policy management.
- **Falco**: CNCF graduated. Userspace rules engine consuming eBPF events. Strong signature library (Falco Rules), good alerting, primarily detection.
- **Tetragon (Isovalent / Cilium)**: in-kernel filtering + enforcement (`KillerActions` to SIGKILL on policy match). Tracing Policies are CRDs. Tightly integrated with Cilium for network identity.
- **Tracee (Aqua)**: signature-based threat detection over eBPF event stream; Rego rules; broad signature catalogue.
- **Cilium**: eBPF networking + NetworkPolicy + Hubble observability. The de-facto eBPF CNI for Kubernetes 2026; replaces kube-proxy; gives identity-aware L3/L4/L7 policy.
- **MITRE ATT&CK for Containers / Cloud**: the threat catalogue your detections should map to (T1611 escape-to-host, T1610 deploy container, T1059 command/script, T1071 C2 over standard protocols, etc.).
- **Kernel & distro baseline (2026)**: Linux 6.x with BTF compiled in (most cloud distros default), `CONFIG_BPF_LSM=y`, `CONFIG_DEBUG_INFO_BTF=y`. Bottlerocket, Talos, AL2023, COS, Flatcar all ship eBPF-ready by default.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Open-source detection | Falco 0.39+, Tetragon 1.3+, Tracee 0.22+ |
| Network policy + L7 | Cilium 1.16+ with Hubble + Tetragon |
| Process / file visibility | Tetragon TracingPolicy CRDs, Falco rules |
| Drift detection | Falco + image-signature mismatch rule, Tetragon enforcement on `mmap` of unsigned binaries |
| Forensics replay | Pixie (CNCF), Tetragon JSON event stream → object storage |
| CWPP / CNAPP commercial | Sysdig Secure, Wiz Runtime, CrowdStrike Falcon Cloud, Palo Alto Prisma Cloud Defender, Datadog Cloud Security |
| Sigma → Falco | `sigma-cli` Falco backend for re-using Sigma detection content |
| Event sink | Falcosidekick → Loki / Elastic / Splunk / SIEM; Tetragon → JSON log collector |
| Distro | Bottlerocket, Talos, AL2023, GKE COS, EKS Bottlerocket, AKS Mariner |

## When to Use This Skill

- Designing the runtime-security layer for a new Kubernetes cluster or fleet of Linux hosts
- Replacing legacy auditd / OSSEC / Wazuh deployments with lower-overhead, container-aware detection
- Investigating a suspected container escape, cryptojacker, or malicious in-cluster process
- Adding inline enforcement (kill / block) for specific high-confidence threats
- Evaluating commercial CNAPP / CWPP tools and want a vendor-neutral baseline
- Building a runbook for SOC analysts handling Falco / Tetragon alerts

## Prerequisites

1. **Kernel inventory**: confirm 5.10+ everywhere (5.15+ recommended), BTF available (`ls /sys/kernel/btf/vmlinux`); identify any nodes still on 4.x that need replacement
2. **Distro confirmation**: `CONFIG_BPF=y`, `CONFIG_BPF_SYSCALL=y`, `CONFIG_BPF_LSM=y`; container-optimized distros pass by default
3. **Privilege model**: eBPF agents need `CAP_BPF` + `CAP_PERFMON` (or `CAP_SYS_ADMIN` on older kernels); plan PSA/PSP exceptions
4. **Telemetry pipeline**: where do events go? SIEM (Splunk / Sentinel / Chronicle), object storage for replay, Slack/PagerDuty for alerts
5. **Detection-engineering capacity**: someone owns rule tuning, false-positive budget, alert quality SLO
6. **Change-management readiness if enforcement is on the table**: kill-policies can take production down — needs a careful rollout, kill-switch, and on-call awareness

## Instructions

### 1. Decide detection-only vs. enforcement

Default 2026 posture: **Falco for detection across the fleet + Cilium NetworkPolicy for L3/L4 enforcement + Tetragon enforcement only on a small, high-confidence set of policies** (e.g., kill any process exec'ing `/usr/bin/curl` from a specific data-plane container that should never shell out).

Enforcement decisions are not just technical — they have an SRE blast-radius. Start in audit-only mode for at least one full release cycle.

### 2. Deploy the runtime sensor

Falco via Helm (modern CO-RE driver, no kernel modules):

```yaml
# values.yaml
driver:
  kind: modern_ebpf
falco:
  json_output: true
  json_include_output_property: true
  priority: notice
falcosidekick:
  enabled: true
  config:
    slack:
      webhookurl: "https://hooks.slack.com/services/..."
    elasticsearch:
      hostport: "https://elastic:9200"
      index: "falco"
```

```bash
helm upgrade --install falco falcosecurity/falco \
  -n falco --create-namespace -f values.yaml
```

Tetragon via Cilium chart:

```bash
helm upgrade --install cilium cilium/cilium --version 1.16.4 \
  -n kube-system \
  --set tetragon.enabled=true \
  --set tetragon.exportFilters='[{"event_set":["PROCESS_EXEC","PROCESS_KPROBE"]}]'
```

For non-Kubernetes hosts (bare metal, EC2, GCE), run Falco as a systemd unit; Tetragon as a static pod or `tetragon` binary.

### 3. Curate detection rules

Start with the upstream rule packs, then layer org-specific rules:

- **Falco upstream**: `falco_rules.yaml` (general), `k8s_audit_rules.yaml`, `application_rules.yaml`. Curate — many rules fire noisily until tuned to your environment.
- **Tetragon TracingPolicy**: write CRDs for the specific binaries / syscalls you care about — much narrower than Falco's broad ruleset.
- **Sigma → Falco** conversion: re-use the broader threat-detection community catalogue.

Example Tetragon TracingPolicy that **kills** any process inside a labeled namespace that tries to exec a shell:

```yaml
apiVersion: cilium.io/v1alpha1
kind: TracingPolicyNamespaced
metadata:
  name: no-shells-in-data-plane
  namespace: payments
spec:
  kprobes:
    - call: "security_bprm_check"
      syscall: false
      args:
        - index: 0
          type: linux_binprm
      selectors:
        - matchArgs:
            - index: 0
              operator: "Postfix"
              values: ["/bin/sh", "/bin/bash", "/bin/dash", "/bin/zsh"]
          matchActions:
            - action: Sigkill
```

### 4. Map detections to MITRE ATT&CK

Every alert rule should carry the tactic/technique it covers. This:

- Drives gap analysis (what techniques have *no* detection?)
- Lets the SOC prioritize during an incident
- Aligns with standard SIEM dashboards

Common high-value detections:

| Technique | Detection signal |
| --- | --- |
| T1611 Container Escape | `cap_capable` denial in non-root container; mount of host paths after start; `unshare` syscalls from a workload pod |
| T1610 Deploy Container | `kubectl exec`/`apply` from non-CI service account; new privileged pod outside admission allow-list |
| T1059 Command/Script | shell exec inside an app pod; interpreter (`python`, `perl`) launched by a non-app process |
| T1543.003 Linux Service | `systemctl enable` / write to `/etc/systemd/system/` from a container |
| T1071 C2 over standard protocols | DNS queries to known-bad domains; outbound connection to non-allow-listed IP ranges |
| T1496 Resource Hijacking (cryptojacker) | exec of `xmrig` / `minerd`; CPU >95% sustained from a workload not in allow-list |
| T1098.001 Account Manipulation (Kubernetes RBAC) | new ClusterRoleBinding granting `cluster-admin`; service account token mount where serviceAccountToken disabled |

### 5. Network-layer eBPF: Cilium + Hubble

Replace kube-proxy with Cilium's eBPF datapath; gain:

- Identity-aware NetworkPolicy (L3/L4 by pod identity, L7 for HTTP/gRPC/Kafka/DNS)
- Flow visibility via Hubble (every connection, every drop, with pod / namespace / identity labels)
- DNS-aware egress policy (allow `api.stripe.com`, deny everything else) without IP allow-list churn
- Mutual authentication (mTLS via SPIFFE) at the eBPF layer

Default-deny baseline:

```yaml
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata:
  name: default-deny
  namespace: payments
spec:
  endpointSelector: {}
  ingress:
    - fromEndpoints: [{matchLabels: {"k8s:io.kubernetes.pod.namespace": "payments"}}]
  egress:
    - toFQDNs: [{matchPattern: "*.stripe.com"}]
    - toEndpoints: [{matchLabels: {"k8s:io.kubernetes.pod.namespace": "kube-system", "k8s:k8s-app": "kube-dns"}}]
      toPorts: [{ports: [{port: "53", protocol: "ANY"}], rules: {dns: [{matchPattern: "*"}]}}]
```

### 6. Tune false-positive budget

Runtime detection lives or dies on signal-to-noise. Define an explicit budget — e.g., **≤ 5 high-priority alerts per analyst per shift, ≥ 75% true-positive rate** — and treat regressions as bugs.

- Baseline noisy rules in audit-only for 1–2 weeks
- For each false positive: either tune the rule (most common) or document and accept
- Track rule MTTA (mean time to acknowledge), MTTR, and FP/TP ratio per rule
- Retire rules that consistently underperform — fewer good rules > many noisy ones

### 7. Forensics-grade event capture

Even when detection misses, you want the kernel event stream when you investigate later.

- Stream every Tetragon / Falco JSON event to object storage (S3 / GCS / Azure Blob), 90+ day retention
- Snapshot `/proc/<pid>/maps`, `/proc/<pid>/exe`, network state on alert (Falco `output` extra fields, Tetragon `process_kprobe` capture)
- Pixie or Inspektor Gadget for ad-hoc replay during IR

### 8. Operate, govern, audit

- **Drift detection**: alert on Falco rule file changes outside GitOps; rules belong in Git, not the cluster
- **Kernel/distro tracking**: subscribe to upstream eBPF security advisories (verifier bypasses, kernel CVEs)
- **Performance budget**: monitor agent CPU/memory; modern eBPF should sit < 5% CPU on busy nodes; investigate spikes (a runaway tracing policy is the usual cause)
- **Compliance mapping**: PCI 10.2 / 11.5, NIST 800-53 SI-4 / AU-2, ISO 27001 A.12.4 — eBPF events provide much of the evidence

## Common Pitfalls

| Pitfall | Why it fails | Fix |
| --- | --- | --- |
| Running Falco with kernel module on modern distros | Brittle, version-pinned, harder to deploy | Use **modern_ebpf** driver (CO-RE, BTF), no module needed |
| Default Falco rules in production unchanged | High noise, alert fatigue | Curate; baseline for 1–2 weeks; retire low-value rules |
| Tetragon `Sigkill` policies rolled out org-wide on day one | One bad policy = mass pod kills | Audit-only first; `Sigkill` only on narrow, high-confidence patterns |
| Treating eBPF visibility as a substitute for admission control | Detects bad containers *after* they run | Defense-in-depth: signed images + admission + runtime |
| No mapping of alerts to ATT&CK | SOC sees decontextualized noise | Every rule tagged with technique; review coverage gaps quarterly |
| Forgetting privileged-pod / hostPath workloads (DBs, CNI) | Generates constant false positives | Per-namespace rule scoping; explicit allow-list with documented justification |
| Streaming events only to a local socket | Alerts vanish when the node dies — exactly when you most need them | Forward to remote SIEM / object store; include node + pod metadata |

## Output Format

Produce a **Runtime Security Design** document:

```markdown
# Runtime Security Design: <cluster / fleet>

## 1. Coverage scope
- Hosts/clusters/distros/kernels in scope; gaps

## 2. Sensor stack
- Falco, Tetragon, Cilium, Hubble — which on which workload tier

## 3. Detection catalogue (rule → ATT&CK)
| Rule | Technique | Severity | Action | FP budget |

## 4. Enforcement policies (Tetragon / Cilium)
| Policy | Scope | Action | Rollout phase | Kill-switch |

## 5. Telemetry & retention
- Event sinks, retention periods, replay capability

## 6. Alert handling runbook
- Per-rule triage steps, escalation, on-call ownership

## 7. Performance & operational SLOs
- CPU/memory ceiling, alert MTTA, FP rate target

## 8. Compliance mapping
- PCI / NIST / ISO / SOC2 controls evidenced
```

## Worked Example

**Subject**: 12-node EKS cluster running fintech APIs + a Kafka pipeline + analytics workers. Bottlerocket nodes, kernel 6.1, Cilium CNI.

Deployed:

- Cilium 1.16 with Hubble + Tetragon enabled
- Falco 0.39 modern-eBPF driver, daemonset on every node
- Falcosidekick → Splunk + PagerDuty (priority ≥ critical pages on-call)
- 27 curated Falco rules + 6 Tetragon TracingPolicies (5 audit-only, 1 enforcing — `no_shell_in_payments_ns`)
- Default-deny CiliumNetworkPolicy in `payments`, `auth`; egress allow-list to Stripe + Plaid

Findings in first 30 days:

| Day | Detection | Action |
| --- | --- | --- |
| 4 | Falco: outbound to TOR exit node from analytics pod | Investigated; legitimate research, allow-listed via egress policy |
| 9 | Tetragon (audit): unexpected `bash` exec inside `payments-api` from a debug sidecar | Removed sidecar from prod manifest; rule promoted to `Sigkill` |
| 17 | Falco: `xmrig` exec inside `analytics-worker` | True positive — compromised dependency in a Python package; Tetragon would have killed it; image quarantined; CVE filed |
| 23 | Cilium: 4,300 dropped DNS queries to `pool.minexmr.com` | Confirms day-17 finding scope |
| 28 | False-positive flood: legitimate `kubectl exec` by SRE | Rule tuned to allow specific RBAC group; alert volume restored |

Outcome: detected and contained an in-the-wild cryptojacker via runtime where SCA had missed the supply-chain compromise.

## Decision Framework

- **Falco vs. Tetragon vs. Tracee?** Falco for breadth + maturity, Tetragon when you want enforcement + tight Cilium integration, Tracee for signature-rich threat detection. Most large fleets run **Falco + Tetragon** together.
- **Open-source vs. commercial CNAPP?** Open-source covers detection/enforcement well; commercial adds managed rules, vulnerability correlation, attack-path visualization, and SOC-ready dashboards. Default to OSS for the data plane and add commercial above it if budget allows.
- **Replace kube-proxy with Cilium?** Yes, in 2026 — eBPF datapath is mature, gives you identity-aware policy and observability for free.
- **When to enable kill / Sigkill enforcement?** Only after the rule has run audit-only for ≥ 1 release with zero false positives, and the on-call team has a documented kill-switch and rollback.
- **eBPF on kernel < 5.10?** Avoid in production; CO-RE/BTF support is incomplete; upgrade the distro.
- **Should we ship raw kernel events to the SIEM?** Filtered, yes (process exec, network connect, file open in sensitive paths). Raw firehose, no — cost and retention will dominate the bill.

## Authoritative References

- Falco documentation: https://falco.org/docs/
- Tetragon documentation: https://tetragon.io/docs/
- Tracee documentation: https://aquasecurity.github.io/tracee/
- Cilium + Hubble: https://docs.cilium.io/
- eBPF official site: https://ebpf.io/
- MITRE ATT&CK for Containers: https://attack.mitre.org/matrices/enterprise/containers/
- NIST SP 800-190 (Application Container Security): https://nvlpubs.nist.gov/nistpubs/SpecialPublications/NIST.SP.800-190.pdf
- Sigma rules + Falco backend: https://github.com/SigmaHQ/sigma
- BPF LSM documentation: https://www.kernel.org/doc/html/latest/bpf/prog_lsm.html
- Linux Foundation eBPF Foundation: https://ebpf.foundation/
- Isovalent Tetragon enforcement guide: https://isovalent.com/blog/post/tetragon-enforcement/

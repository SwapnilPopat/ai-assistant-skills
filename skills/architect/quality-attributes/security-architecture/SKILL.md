---
name: security-architecture
description: Design zero-trust, defense-in-depth security architectures aligned to NIST SP 800-207, NIST CSF 2.0, and OWASP ASVS 5.0. Use when introducing new services, data flows, identities, or trust boundaries.
---

# Security Architecture

Security is an architectural property, not a feature bolted on at the end. Design with zero standing trust, layered controls, and threat models that are versioned alongside the code.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Reference model | NIST SP 800-207 Zero Trust, NIST CSF 2.0 |
| App security baseline | OWASP ASVS 5.0, OWASP Top 10:2025 |
| Workload identity | SPIFFE/SPIRE, cloud-native workload identity |
| Service mesh / mTLS | Istio Ambient, Linkerd 2.16, Cilium Mesh |
| Policy as code | OPA/Rego, Kyverno 1.13, Cedar |
| Secrets | HashiCorp Vault, cloud KMS + CSI driver, no long-lived static secrets |
| Supply chain | SLSA v1.1, Sigstore (cosign), in-toto, SBOM (CycloneDX 1.6) |
| Threat modeling | STRIDE + LINDDUN, Threagile or pytm in repo |
| Runtime | Falco, Tetragon, eBPF-based detection |
| Data protection | AEAD (AES-GCM/ChaCha20), envelope encryption, confidential computing where required |

## When to Use
- New service, public endpoint, or third-party integration.
- Crossing a trust boundary (tenant, region, classification).
- Handling regulated data (PII, PHI, PCI, export-controlled).
- Migrating from perimeter trust to zero trust.

## Prerequisites
- Asset inventory and data classification.
- Identity provider with OIDC + workload identity federation.
- CI/CD with signed artifacts and SBOM generation.
- Logging pipeline able to retain audit events per compliance window.

## Instructions

### 1. Map trust boundaries and data flows
```mermaid
flowchart LR
  U[User] -- OIDC --> EDGE[Edge / WAF]
  EDGE -- mTLS --> API[API Gateway]
  API -- mTLS+JWT --> SVC[Service A]
  SVC -- SPIFFE ID --> DB[(Encrypted DB)]
  SVC -- short-lived token --> KMS[KMS]
  classDef tb fill:#fdd,stroke:#900;
  class EDGE,API,SVC,DB tb
```

### 2. Threat model with STRIDE + LINDDUN
Run per service and per data flow; persist in repo.

```yaml
# threats/checkout.yaml (pytm style)
component: checkout-api
threats:
  - id: T-S-01
    category: Spoofing
    description: Forged service-to-service call
    mitigation: SPIFFE mTLS + JWT audience check
    asvs: V2.7
  - id: T-I-02
    category: Information disclosure
    description: PII in logs
    mitigation: structured logger with redaction policy
    asvs: V8.3
```

### 3. Apply zero-trust controls per layer
- Identity: short-lived OIDC tokens (<= 1h), workload identity for services, no shared secrets.
- Network: deny-all default, mTLS everywhere, egress allowlist.
- Device/posture: signed attestations for sensitive workloads (TPM/Nitro/SEV-SNP).
- Data: encrypt at rest (KMS), in transit (TLS 1.3), in use (confidential computing where justified).

### 4. Encode policy as code
```rego
# opa: deny pods without signed image and SBOM
package kubernetes.admission
deny[msg] {
  input.request.kind.kind == "Pod"
  some c
  c := input.request.object.spec.containers[_]
  not startswith(c.image, "registry.acme.io/")
  msg := sprintf("untrusted image: %s", [c.image])
}
deny[msg] {
  some c
  c := input.request.object.spec.containers[_]
  not c.image_signature_verified
  msg := sprintf("unsigned image: %s", [c.image])
}
```

### 5. Harden the supply chain
- SLSA v1.1 build level 3 minimum for production artifacts.
- cosign sign + verify in admission controller.
- Generate CycloneDX SBOM, scan with Grype/Trivy in CI, gate on KEV + critical CVEs.

### 6. Map controls to ASVS 5.0 and CSF 2.0
| ASVS section | Control implementation | CSF 2.0 function |
| --- | --- | --- |
| V1 Architecture | Threat model in repo | GV.RM, ID.AM |
| V2 Auth | OIDC + WebAuthn step-up | PR.AA |
| V8 Data | Field-level encryption | PR.DS |
| V10 Malicious code | Cosign + SLSA | PR.PS |
| V14 Config | OPA gating, IaC scan | PR.IR |

### 7. Continuous verification
- Purple-team scenarios per quarter.
- Detection-as-code: Sigma rules in repo, tested against sample logs.
- Break-glass paths audited and time-boxed.

## Common Pitfalls
| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| "VPN = zero trust" | Network location is not identity | Enforce per-request identity + policy |
| Long-lived API keys | Stolen creds = full blast radius | Workload identity + short TTL tokens |
| Threat model in a slide deck | Drifts from reality immediately | Store as code next to the service |
| Single signing key for everything | One compromise rotates the world | Per-environment keys, rotation playbook |
| Ignoring egress | Exfil via misconfigured workload | Default-deny egress + allowlist |

## Output Format
- `docs/security/threat-models/<service>.yaml`
- `docs/security/controls-matrix.md` (ASVS x service)
- `policies/opa/*.rego`, `policies/kyverno/*.yaml`
- ADR documenting trust boundary changes
- Runbook: incident, key rotation, break-glass

## Authoritative References
- [NIST SP 800-207 Zero Trust Architecture](https://csrc.nist.gov/pubs/sp/800/207/final)
- [NIST Cybersecurity Framework 2.0](https://www.nist.gov/cyberframework)
- [OWASP ASVS 5.0](https://owasp.org/www-project-application-security-verification-standard/)
- [SLSA v1.1](https://slsa.dev/)
- [SPIFFE / SPIRE](https://spiffe.io/)
- [CISA Zero Trust Maturity Model 2.0](https://www.cisa.gov/zero-trust-maturity-model)

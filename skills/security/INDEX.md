# security Index

- Total skills: 70
- Plugin folders: 8
- Standalone skill folders: 1
- Last updated: 2026-04-30

## Plugins

| Plugin | Skills |
| --- | ---: |
| [application-security](./application-security/) | 9 |
| [compliance-governance](./compliance-governance/) | 8 |
| [incident-response](./incident-response/) | 8 |
| [infrastructure-security](./infrastructure-security/) | 10 |
| [secure-development](./secure-development/) | 11 |
| [security-operations](./security-operations/) | 7 |
| [security-toolkit](./security-toolkit/) | 7 |
| [threat-modeling](./threat-modeling/) | 10 |

## Standalone Skills

| Skill | Purpose |
| --- | --- |
| [iam-and-zero-trust](./iam-and-zero-trust/) | NIST 800-207 ZT, federated SSO, workload identity, JIT elevation, policy-as-code |

## 2026-baseline additions (this revision)

- **`application-security/llm-application-security`** — OWASP LLM Top 10 2025: prompt injection, RAG poisoning, agentic-tool blast-radius, output-handling, unbounded consumption
- **`secure-development/software-supply-chain-security`** — SLSA v1.1, in-toto, Sigstore (cosign / Rekor / Fulcio), CycloneDX 1.6 / SPDX 3.0 SBOMs, OpenVEX, EU CRA / SSDF compliance
- **`secure-development/post-quantum-cryptography-migration`** — NIST FIPS 203/204/205 (ML-KEM, ML-DSA, SLH-DSA), hybrid TLS (`X25519MLKEM768`), CNSA 2.0 timeline, harvest-now-decrypt-later defense
- **`infrastructure-security/ebpf-runtime-security`** — Falco, Tetragon, Tracee, Cilium + Hubble, MITRE ATT&CK for Containers, in-kernel detection + enforcement
- **`infrastructure-security/workload-identity-federation`** — keyless CI: GitHub Actions / GitLab / Buildkite / Terraform Cloud OIDC federated to AWS STS, GCP WIF, Azure Federated Credentials, Vault, SPIFFE/SPIRE
- **`threat-modeling/ai-model-security`** — MITRE ATLAS, OWASP ML Top 10, NIST AI 100-2 e2025, model theft / poisoning / inversion / serialization-RCE, EU AI Act Article 15
- **`secure-development/cryptography-selection`** — modernized to full Tier-A: AES-GCM-SIV, XChaCha20-Poly1305, Ed25519, hybrid PQ KEX, PASETO v4, crypto-agility, CBOM


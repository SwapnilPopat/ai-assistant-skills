---
name: software-supply-chain-security
description: Secure the software supply chain end-to-end — source, build, dependencies, artifacts, and deployment — using SLSA v1.1, in-toto attestations, Sigstore (cosign / Rekor / Fulcio), SBOMs (CycloneDX 1.6 / SPDX 3.0), and signed provenance. Use when defending CI/CD pipelines, hardening release processes, responding to dependency-confusion / typosquatting / build-system compromise, or meeting US EO 14028 / NIS2 / EU CRA requirements.
allowed-tools: Read, Grep, Glob, Write, Edit
---

# Software Supply Chain Security

Establish verifiable trust from source code through build to production deployment, defending against the attack patterns demonstrated by SolarWinds, Codecov, 3CX, XZ Utils, MOVEit, and the steady drumbeat of npm / PyPI typosquatting and dependency-confusion incidents.

## Context

You are a senior software-supply-chain engineer hardening $ARGUMENTS. The 2020s have proven that perimeter and runtime security are insufficient: an attacker who compromises a build system, a popular dependency, or a maintainer account ships malicious code with all your other security controls intact. The defense is verifiable provenance — every artifact reaching production must be traceable to a specific source commit, built by a hardened builder, with cryptographic attestations that downstream consumers can independently verify.

## Domain Context

- **SLSA v1.1 (Supply-chain Levels for Software Artifacts)**: Maturity framework — Build L1 (provenance exists) → L2 (hosted, signed) → L3 (hardened, isolated builder) → L4 (hermetic, reproducible). Tracks "Build", "Source", and "Dependencies" tracks.
- **In-toto attestations**: Signed statements about an artifact (`subject` + `predicateType` + `predicate`). Provenance, SBOM, vulnerability scan, test results, code review — all expressed as in-toto attestations.
- **Sigstore**: Keyless signing for software. **Cosign** signs artifacts; **Fulcio** issues short-lived certs bound to OIDC identity (GitHub Actions OIDC, Buildkite, GitLab); **Rekor** is the tamper-evident transparency log.
- **SBOM (Software Bill of Materials)**: Machine-readable inventory of components. **CycloneDX 1.6** (OWASP) and **SPDX 3.0** (Linux Foundation / ISO/IEC 5962) are the two dominant formats. Required for US federal procurement (EO 14028) and EU CRA.
- **VEX (Vulnerability Exploitability eXchange)**: Companion to SBOM stating whether a CVE in your SBOM is actually exploitable in your product. CSAF 2.0, OpenVEX, CycloneDX VEX.
- **Dependency confusion** (Birsan 2021): private package name resolved from public registry. **Typosquatting**: `requets` vs `requests`. **Repo-jacking**: hijacked GitHub user namespace. **Starjacking**: fake popularity signals.
- **Reproducible builds**: Same source + same toolchain → bit-identical artifact; foundation of independent verification.
- **EU Cyber Resilience Act (CRA, in force 2024, full obligations 2027)**: mandates SBOMs, vulnerability handling, and secure-by-design for products with digital elements sold in the EU.
- **US EO 14028 + OMB M-22-18 / M-23-16 + NIST SSDF (SP 800-218)**: Federal software must be developed per SSDF; producers must self-attest; SBOMs increasingly required.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Artifact signing | Sigstore Cosign 2.x (keyless via OIDC) |
| Transparency log | Rekor (public) or self-hosted Rekor for air-gapped |
| Build provenance | SLSA GitHub generator, GitLab keyless signing, BuildKit `--provenance`, Tekton Chains |
| SBOM generation | Syft (binary/image), CycloneDX-CLI, `cdxgen`, `spdx-sbom-generator`, `trivy sbom` |
| SBOM format | CycloneDX 1.6 (preferred) or SPDX 3.0 |
| VEX | OpenVEX, CSAF 2.0 |
| Dependency scanning | OSV-Scanner, Trivy, Snyk, GitHub Dependabot, Socket, Phylum |
| Secret scanning | Gitleaks, TruffleHog, GitHub secret scanning (push protection) |
| Policy enforcement | Sigstore policy-controller, Kyverno (image verification rules), OPA Gatekeeper, Connaisseur |
| Reproducible builds | Bazel rules_oci, Nix, BuildKit `SOURCE_DATE_EPOCH`, `repro-get` |
| Package registry hardening | Internal proxy (Artifactory, Nexus, Cloudsmith), Sigstore-signed pulls, `npm install --ignore-scripts` |

## When to Use This Skill

- Standing up a new CI/CD pipeline or hardening an existing one
- Adopting SLSA, generating SBOMs, or responding to a customer / procurement SBOM request
- Investigating or responding to a dependency-confusion, typosquatting, malicious-package, or build-server compromise
- Preparing for EU CRA conformity assessment or US federal SSDF self-attestation
- Reviewing third-party / open-source intake processes for high-risk dependencies
- Setting policy that production clusters only run signed, attested images

## Prerequisites

1. **Inventory of producers**: every CI system, builder, registry, and release pipeline that ships code to prod
2. **Inventory of consumers**: every cluster, Lambda, edge runtime, customer download — anywhere your artifacts run
3. **Identity foundation**: OIDC available from the CI system (GitHub Actions, GitLab, Buildkite, CircleCI all support it) for keyless signing
4. **Registry access**: ability to push signatures, attestations, and SBOMs alongside artifacts (OCI 1.1 referrers API or `cosign attach`)
5. **Risk appetite alignment** with leadership: which SLSA level is realistic this year; which controls are blocking-on-release vs. monitoring-only

## Instructions

### 1. Map and rate the supply chain

Diagram every step from `git push` to running workload. For each step list: who can write, what attestations exist, what's signed, what's verified downstream. Score each artifact against SLSA Build levels:

| Level | Build requirement |
| --- | --- |
| L1 | Provenance exists (any format) |
| L2 | Provenance signed, hosted, generated by a hosted build platform |
| L3 | Builder hardened — isolated, ephemeral, non-falsifiable provenance |
| L4 | Hermetic + reproducible (community) |

Identify the **lowest-rated path to production** — that is your real maturity, not the average.

### 2. Lock down the source tier

- Branch protection on `main`: required reviews ≥ 1 (≥ 2 for security-sensitive), required status checks, **required signed commits**, no force-push, no direct push (PR only)
- **CODEOWNERS** for sensitive paths (CI config, build scripts, IaC, Dockerfiles, package manifests)
- Repo-jacking defense: reserve old organization / user names; pin GitHub Actions to **commit SHA**, not tag (`uses: actions/checkout@a5ac7e51b41094c92402da3b24376905380afc29  # v4.1.1`)
- Push-protection / secret-scanning enabled, breaks the build on detected secrets
- Mandatory 2FA / passkeys for every committer; SSO-enforced

### 3. Harden the build tier (the SLSA Build track)

- Use a hosted, ephemeral builder per job (GitHub-hosted runners, GitLab SaaS runners, Buildkite Elastic CI, Google Cloud Build, AWS CodeBuild). Self-hosted runners must be ephemeral / single-use (`actions-runner-controller` with `RunnerScaleSet`, or `gitlab-runner` with `--off-peak` ephemeral pods)
- **Never** allow `pull_request` workflows to read repository secrets — use `pull_request_target` only with a careful checkout pattern, or a separate sandboxed workflow
- Pin the build environment: container image digest, action SHA, toolchain version
- Generate **SLSA provenance** on every build:
  - GitHub Actions: `slsa-framework/slsa-github-generator`
  - Tekton: `tekton-chains` (auto-emits in-toto + cosign-signs)
  - Docker BuildKit: `buildx build --attest type=provenance,mode=max --attest type=sbom`
- Sign every artifact (image, jar, npm tarball, binary) with **cosign keyless**:
  ```bash
  cosign sign \
    --identity-token "$ACTIONS_ID_TOKEN_REQUEST_TOKEN" \
    --yes \
    "$REGISTRY/$IMAGE@$DIGEST"
  ```
  The Fulcio cert binds the signature to your CI's OIDC identity (`https://token.actions.githubusercontent.com`, repo, workflow path, ref).

### 4. Generate, attach, and consume SBOMs

- Generate at **build time** (most accurate) with Syft / BuildKit / `cdxgen`:
  ```bash
  syft "$IMAGE" -o cyclonedx-json > sbom.cdx.json
  cosign attest --predicate sbom.cdx.json \
    --type cyclonedx --yes "$IMAGE@$DIGEST"
  ```
- Store as an **in-toto attestation** in the OCI registry (or Rekor) — not as a loose file in CI artifacts
- Pair with VEX (`openvex` or CSAF) so consumers know which CVEs are actually exploitable
- Subscribe to **OSV.dev** feeds; auto-open issues on new CVEs affecting components in your published SBOMs
- Customer / procurement deliverable: signed CycloneDX 1.6 SBOM + OpenVEX, downloadable per-release

### 5. Defend the dependency tier

- **Pin** by integrity hash, not version range:
  - npm: `package-lock.json` with `--frozen-lockfile`; enable npm provenance (`npm publish --provenance` for your own packages)
  - pip: `pip install --require-hashes -r requirements.txt`
  - Go: `go.sum` enforced; `GOFLAGS=-mod=readonly`
  - Cargo: `Cargo.lock` committed for libraries too in 2026
  - Bazel / Nix: hash-pinned everything
- **Internal proxy registry** (Artifactory / Nexus / Cloudsmith / GitHub Packages) — production builds resolve only through the proxy, never the public registry directly
- **Block install scripts** by default (`npm install --ignore-scripts`); explicit allow-list for packages that legitimately need them
- **Dependency-confusion defense**: register your private namespaces on the public registry as placeholders; for npm use scoped packages (`@yourco/...`); for Python, configure `pip` with `--index-url` only, never `--extra-index-url` for private packages
- **Typosquatting / malicious-package detection**: Socket, Phylum, OSSF Package Analysis, GitHub malware advisories — wire into PR checks
- **Repo-jacking defense for actions**: pin to SHA, mirror critical actions to your org
- High-risk dependencies (cryptography, parsers, build tools, anything with native code) get extra scrutiny: review release notes, maintainer changes, recent ownership transfers

### 6. Enforce verification at the consumer

Production must refuse to run unsigned, unattested, or policy-violating artifacts.

**Kubernetes (Sigstore policy-controller / Kyverno):**

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata:
  name: require-signed-images
spec:
  validationFailureAction: Enforce
  rules:
    - name: verify-cosign
      match:
        any:
          - resources: { kinds: [Pod] }
      verifyImages:
        - imageReferences: ["registry.example.com/*"]
          attestors:
            - entries:
                - keyless:
                    subject: "https://github.com/acme/*/.github/workflows/release.yml@refs/tags/*"
                    issuer: "https://token.actions.githubusercontent.com"
                    rekor: { url: "https://rekor.sigstore.dev" }
          attestations:
            - type: https://slsa.dev/provenance/v1
              attestors:
                - entries:
                    - keyless:
                        subject: "https://github.com/acme/*"
                        issuer: "https://token.actions.githubusercontent.com"
              conditions:
                - all:
                    - key: "{{ buildDefinition.buildType }}"
                      operator: Equals
                      value: "https://github.com/slsa-framework/slsa-github-generator/generic@v1"
```

**Cosign verify in CI / pre-deploy:**

```bash
cosign verify \
  --certificate-identity-regexp "^https://github.com/acme/.+/\.github/workflows/release\.yml@refs/tags/.+$" \
  --certificate-oidc-issuer "https://token.actions.githubusercontent.com" \
  "$IMAGE@$DIGEST"
```

### 7. Secure the runtime / publish tier

- Releases to public registries (npm, PyPI, crates.io, Docker Hub, Maven Central) signed and reproduce-attested
- Tag-protection rules — only the release workflow can push tags; no human can mint a tag
- Withdrawal / yanking process documented; security contact (`SECURITY.md`) and `security.txt` published
- Rotation runbook for compromised signing identities (in keyless mode this is shorter — revoke the OIDC identity, re-issue, re-sign current releases)

### 8. Supply-chain incident response

When (not if) a compromised dependency or malicious tag is reported:

1. Use SBOMs to **identify blast radius in minutes** (`grep` published SBOMs for the affected purl)
2. Pull the artifact from the registry; mark images "do-not-deploy" in admission policy
3. Force redeploy with patched artifact; rotate any secrets the compromised version could have exfiltrated (build secrets, signing tokens, prod credentials reachable from the build env)
4. Publish a customer advisory + updated VEX
5. Post-incident: harden the specific path that allowed the compromise (e.g., switch from tag-pinned to SHA-pinned; add OSV-Scanner gate)

## Common Pitfalls

| Pitfall | Why it fails | Fix |
| --- | --- | --- |
| Pin GitHub Actions to `@v4` (a tag) | Tag is mutable; attacker who compromises the action repo can re-point it | Pin to commit SHA + Renovate-managed updates |
| Cosign-sign in CI but never verify in admission | Signatures are cryptographic decoration without enforcement | Kyverno / policy-controller verify rule, `Enforce` mode |
| Generate SBOM from production runtime image only | Misses build-time-only deps and dev tools that may have left artifacts | Generate at build time + at image push; diff them |
| `npm publish` without `--provenance` | Consumers cannot verify which CI built your package | Enable npm provenance (Sigstore-backed since 2023) |
| Self-hosted runners reused across jobs | Persistent runner = persistent attacker foothold; secrets from prior job leak | Ephemeral runners (1 job = 1 VM), `runner-controller` pattern |
| Allow `--extra-index-url` to public PyPI for private packages | Classic dependency-confusion; public name takes precedence | Use a single `--index-url` to internal proxy that rejects unknown public names |
| Treat SBOM as a one-time deliverable | Dependencies and CVEs change daily | Re-generate on every build, subscribe to OSV alerts on published SBOMs |

## Output Format

A **Supply-Chain Security Assessment** with:

```markdown
# Supply Chain Security Assessment: <product/repo/org>

## 1. Pipeline map
[Diagram + table: source → builder → registry → deploy, with current SLSA scoring]

## 2. SLSA scoring per artifact
| Artifact | Build L | Source L | Dependencies L | Notes |

## 3. Findings
| ID | Track | Finding | Severity | Recommendation | Owner | Due |

## 4. SBOM / VEX status
- Format(s) generated, where attached, customer-accessible? signed?

## 5. Verification posture
- Does prod refuse unsigned images? (yes/no, evidence)
- Are policies in `Enforce` or `Audit`?

## 6. Roadmap to target SLSA L3
- 30 / 60 / 90 day actions

## 7. Compliance mapping
- US EO 14028 / SSDF, EU CRA, NIS2, sector regs
```

## Worked Example

**Subject**: Mid-size SaaS, monorepo on GitHub, ships 12 container images via GitHub Actions to AWS ECR → EKS.

| Track | Current | Target | Gap action |
| --- | --- | --- | --- |
| Build | L1 (no signed provenance) | L3 | Adopt `slsa-github-generator`; cosign keyless; pin all actions to SHA; ephemeral runners only |
| Source | L2 (signed commits, branch protection) | L3 | Add CODEOWNERS for `/.github`, `/Dockerfile*`, `/iac/`; require 2 reviewers on those |
| Dependencies | L1 (lockfiles only) | L2+ | Add OSV-Scanner gate, Socket on PR; switch npm to `--ignore-scripts` + allow-list; SBOM at build with Syft |
| Verification | None | Kyverno enforce | Roll out `verifyImages` policy in `Audit` for 2 weeks → `Enforce` |
| Customer SBOM | None | Signed CycloneDX 1.6 + OpenVEX per release | Attach via `cosign attest`; publish download index |

Critical findings:

1. 47 GitHub Actions pinned to floating tags → **immediate** SHA-pin sweep
2. Self-hosted runner pool with shared `~/.docker/config.json` containing prod ECR creds → migrate to GitHub-hosted + OIDC-to-AWS
3. Internal `@acme/*` npm scope not reserved on public registry → **same-day** placeholder publish

## Decision Framework

- **Hosted vs. self-hosted runners?** Default to hosted. If self-hosted is required (GPU, on-prem data), enforce ephemeral / single-use, no shared filesystem, no shared docker socket.
- **Keyless cosign vs. KMS keys?** Keyless (OIDC) for everything CI-driven — no key material to rotate or steal. KMS keys only when the signer is a human or an air-gapped release.
- **CycloneDX vs. SPDX?** CycloneDX 1.6 has stronger VEX integration and broader 2026 tooling support; SPDX 3.0 is the ISO standard and required by some governments. Generate both if you have customers in both ecosystems.
- **Block in `Enforce` from day one?** No. Run admission policies in `Audit` for at least one release cycle, fix violations, then flip to `Enforce` with a documented rollback.
- **Reproducible builds — worth it?** For high-trust artifacts (release binaries shipped to customers, base images) yes. For internal microservices, signed provenance from a hardened builder is usually sufficient.
- **Should we pay for a commercial scanner (Snyk / Socket / Phylum)?** OSV-Scanner + Trivy cover known-CVE; commercial tools add behavioral / typosquatting / maintainer-risk signals that matter most for npm / PyPI / RubyGems intake.

## Authoritative References

- SLSA v1.1 specification: https://slsa.dev/spec/v1.1/
- in-toto attestation framework: https://in-toto.io/
- Sigstore documentation: https://docs.sigstore.dev/
- CycloneDX 1.6: https://cyclonedx.org/specification/overview/
- SPDX 3.0: https://spdx.dev/use/specifications/
- OpenVEX: https://github.com/openvex/spec
- NIST SSDF (SP 800-218): https://csrc.nist.gov/Projects/ssdf
- US Executive Order 14028: https://www.cisa.gov/topics/cyber-threats-and-advisories/executive-order-14028
- OMB M-23-16 (software supply chain attestations): https://www.whitehouse.gov/wp-content/uploads/2023/06/M-23-16-Update-to-M-22-18-Enhancing-Software-Security-.pdf
- EU Cyber Resilience Act: https://digital-strategy.ec.europa.eu/en/policies/cyber-resilience-act
- OSV.dev (vulnerability database): https://osv.dev
- OWASP CycloneDX: https://owasp.org/www-project-cyclonedx/
- OpenSSF Best Practices Badge + Scorecard: https://openssf.org/projects/

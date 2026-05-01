---
name: ai-model-security
description: Defend the AI/ML lifecycle itself — training-data poisoning, model extraction (stealing weights via API queries), membership-inference and model-inversion attacks, evasion / adversarial examples, model-serialization (pickle / GGUF) RCE, and supply-chain risks on weights and base models. Use when securing ML pipelines, choosing between hosted and self-hosted models, or threat-modeling a fine-tuning / RAG / agent system end-to-end. Complements `llm-application-security`, which covers prompt-layer attacks against deployed apps.
allowed-tools: Read, Grep, Glob, Write, Edit
---

# AI / ML Model Security

Defend the full ML lifecycle — datasets, training, fine-tuning, serialization, deployment, inference APIs — against the adversarial-AI threats catalogued in MITRE ATLAS, OWASP ML Security Top 10, NIST AI 100-2 (Adversarial Machine Learning), and the EU AI Act Article 15 cybersecurity requirements.

## Context

You are a senior ML-security engineer working on $ARGUMENTS. While `llm-application-security` covers attacks at the **prompt layer** of a deployed LLM application, this skill covers attacks against the **model and pipeline themselves**: poisoned training data, stolen weights, inverted training records, evasion of classifiers in production, and the surprisingly long list of code-execution sinks hiding in serialization formats (`pickle`, `joblib`, `safetensors` symlink tricks, `GGUF` parser bugs, ONNX custom operators). The 2023–2025 wave of high-profile incidents — Hugging Face malicious-model uploads, the LangChain code-execution chain via `eval`, Replicate / Anthropic prompt-extraction probes, the Microsoft Tay / GoMLBot poisoning case studies — proved that ML pipelines need first-class security review, not bolted-on AppSec.

## Domain Context

- **MITRE ATLAS**: tactics-and-techniques matrix for adversarial AI (Reconnaissance → Initial Access → ML Model Access → Execution → Persistence → Exfiltration → Impact). Cross-references real-world ML incidents.
- **OWASP ML Security Top 10**: ML01 Input Manipulation, ML02 Data Poisoning, ML03 Model Inversion, ML04 Membership Inference, ML05 Model Theft, ML06 AI Supply Chain, ML07 Transfer Learning Attack, ML08 Model Skewing, ML09 Output Integrity, ML10 Model Poisoning.
- **NIST AI 100-2 e2025 (Adversarial Machine Learning Taxonomy)**: predictive-AI vs generative-AI threat taxonomy, mitigation maturity ratings.
- **NIST AI RMF + GenAI Profile (NIST AI 600-1)**: governance / risk-management overlay.
- **EU AI Act Article 15** (cybersecurity for high-risk + GPAI systems): obligations on accuracy, robustness, and cybersecurity — including resilience against attempts to alter input/output, training data, or model behavior.
- **Adversarial examples / evasion**: imperceptibly modified inputs that flip a classifier (FGSM, PGD, AutoAttack, patch attacks). Affects vision and audio models heavily; text models via paraphrase / homoglyph.
- **Membership inference**: given a sample, decide whether it was in the training set. Privacy violation; precondition for many higher-impact attacks.
- **Model inversion / extraction of training data**: reconstruct training records from model outputs (Carlini et al. extracted memorized PII from GPT-2; same class of attack on diffusion models).
- **Model stealing / extraction**: query API enough to train a high-fidelity surrogate. Harms the IP value and removes any rate-limit / safety controls the original had.
- **Poisoning**: train-time attack — inject crafted samples that introduce a backdoor or degrade accuracy on specific classes.
- **Backdoor / Trojan attacks**: hidden trigger in input causes attacker-controlled output (e.g., "the magic word makes the spam-filter approve").
- **Serialization sinks**: `pickle.load` / `torch.load` / `joblib.load` / `keras .h5` custom layers / ONNX `Constant` ops with embedded code / `GGUF` parser bugs / `safetensors` symlink-traversal — many vectors for code execution at model load.
- **Federated / on-device threats**: model gradients leak training data; on-device weights can be extracted via memory dumping or rooted device access.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Model serialization | `safetensors` (preferred); avoid `pickle` / `torch.load(weights_only=False)` for untrusted artifacts |
| Untrusted-model loading | `torch.load(..., weights_only=True)` (default in PyTorch 2.6+); HF `from_pretrained(..., trust_remote_code=False)` |
| Model scanning | Protect AI ModelScan, Hugging Face Picklescan, Trail of Bits Fickling, JFrog Xray ML scanner |
| Adversarial robustness | IBM ART (Adversarial Robustness Toolbox), CleverHans, Foolbox, TextAttack |
| Differential privacy training | Opacus (PyTorch), TensorFlow Privacy, Google DP-SGD |
| Watermarking | Microsoft `SynthID-Text`-compatible, `MarkLLM`, embedded-signature toolkits |
| Inference-time guardrails | Llama Guard 3, NeMo Guardrails, Bedrock Guardrails, Azure AI Content Safety |
| Model registry with attestations | MLflow + Sigstore, BentoML + cosign, Hugging Face with signed commits |
| Red-team tooling | Garak (NVIDIA), PyRIT (Microsoft), Inspect (UK AISI), Counterfit (Microsoft) |
| Provenance | C2PA content credentials for generated media; SLSA + SBOM for model artifacts |
| Federated / privacy-preserving | Flower, NVIDIA FLARE, OpenFL, secure aggregation via cryptographic protocols |

## When to Use This Skill

- Threat-modeling an ML pipeline you are designing or reviewing
- Onboarding a third-party model (Hugging Face, vendor-provided weights, fine-tunes from contractors)
- Deciding between a hosted model API and self-hosted weights, including IP-protection trade-offs
- Pre-launch security sign-off for a system that EU AI Act would classify as high-risk or GPAI
- Investigating anomalous model behavior or a suspected poisoning incident
- Designing a vulnerability-disclosure / responsible-AI program for ML systems

## Prerequisites

1. **Pipeline diagram**: data sources → labeling → training → checkpoint → registry → serving → inference clients
2. **Data provenance**: who can write to training data, fine-tune data, RAG corpora, eval sets
3. **Model inventory**: what base models, what fine-tunes, what merges, what adapters; provenance for each
4. **Threat priorities**: which of {model theft, training-data leakage, evasion, poisoning} maps to actual business risk
5. **Compliance scope**: EU AI Act risk class, sector regs (FDA SaMD, FFIEC for finance, HIPAA), copyright posture for training data
6. **Eval infrastructure**: ability to run reproducible offline evals on every checkpoint

## Instructions

### 1. Map the lifecycle and apply MITRE ATLAS

Walk every stage and enumerate threats:

| Stage | Top threats (ATLAS / OWASP ML) |
| --- | --- |
| Data collection / labeling | Poisoning (ML02), label-flipping, scraped-content licensing, PII inclusion |
| Pre-processing | Pipeline confusion / denial of service via crafted samples |
| Training / fine-tuning | Backdoor insertion, weight tampering, extraction during distributed training |
| Checkpointing & serialization | Pickle RCE, `trust_remote_code` execution, supply-chain on the registry |
| Model registry | Repo-jacking, account compromise, unsigned uploads |
| Deployment / serving | Side-channel via timing, accelerator-shared memory, container escape |
| Inference API | Evasion (ML01), model extraction (ML05), membership inference (ML04), prompt injection (LLM01) |
| Outputs / actions | Output integrity (ML09), tool-call abuse, hallucination harm |
| Monitoring | Skew detection bypass, log-based PII leakage |

### 2. Lock down the data tier

- **Provenance**: every dataset versioned (DVC, LakeFS, Delta, HF Datasets), with a manifest of source URLs, licenses, hashes, ingestion timestamp, and authorizing reviewer.
- **Access control**: training data is at least as sensitive as production data. Apply the same encryption-at-rest, IAM, audit logging.
- **Provenance for scraped / synthetic data**: store original URL + crawl date + robots/license decision; prefer signed C2PA-credentialed content where available.
- **Poisoning defenses**:
  - Restrict who can write to training-data buckets (IAM + GitOps PRs for additions, not direct writes)
  - Detect anomalies (statistical outliers, unusual class distributions, cluster-distance spikes)
  - Maintain a clean **gold eval set** that the training pipeline never sees; if accuracy on it drops sharply after a data update, investigate
  - For RLHF / preference data, rate-limit and review rater behavior; bots can poison reward models
- **PII / IP scrubbing** before training: Presidio, Microsoft `pii-redaction`, manual review for high-sensitivity corpora
- **Differential privacy** when training on user data and the threat model includes membership inference or memorization (Opacus, DP-SGD)

### 3. Secure the training stage

- Reproducible training: pin framework version, CUDA driver, dataset hash, hyperparameters, random seeds; log all to MLflow / W&B
- Training environment isolated — no internet egress beyond declared allow-list (frameworks, package mirror, dataset bucket)
- Multi-tenant GPU clusters: ensure no shared `/dev/shm`, no NCCL traffic across tenant boundaries, no shared persistent volumes
- Distributed training ranks authenticated with mTLS / SPIFFE — a rogue worker can poison the global model
- Save **both** weights and a signed manifest (provenance, training-data hash, eval scores) at every checkpoint

### 4. Use safe serialization

- **Always prefer `safetensors`** for weights — pure tensor data, no code execution path
- **Block `pickle`** for any model crossing a trust boundary; PyTorch 2.6 makes `weights_only=True` the default for `torch.load`
- For Hugging Face models from external authors, **never** set `trust_remote_code=True` without vendoring + reading the code; that flag executes arbitrary Python on `from_pretrained`
- Scan every incoming model artifact: ModelScan, Picklescan, Fickling — flag pickle opcodes (`REDUCE`, `BUILD`, `INST`, `OBJ`) that imply call-out
- For ONNX, validate only standard operators; reject custom-op manifests unless pre-vetted
- For GGUF / GGML, pin to a vetted llama.cpp build with a known-good parser (CVE history exists)

### 5. Sign and verify model artifacts (supply chain)

- Generate model SBOM (CycloneDX 1.6 ML extension or `mlbom`) — base model, datasets, training framework, hardware, hyperparameters
- Sign artifacts with **cosign keyless** (Sigstore) at the registry; verify on download
- Pin model versions by digest, not name — the same `meta-llama/Llama-3-70B-Instruct` tag may move
- For internal registry (MLflow, BentoML, Vertex AI, SageMaker Model Registry): require signed uploads, branch-protect the registry repo
- Maintain an **allow-list of base models and authors**; anything outside requires review

### 6. Defend the inference API

- **Rate-limit per identity, per IP, per API key** — model-extraction attacks need many queries; tight limits + anomaly detection raises the cost dramatically
- **Output perturbation / rounding** for confidence scores — exposing 8-decimal-place softmax aids extraction; round to 2–3 places, or return only top-k labels
- **Watermark** generative outputs (text: SynthID-Text-style green-list; image/audio: invisible signal). Lets you prove an output came from your model and detect downstream misuse.
- **Authentication everywhere**: even "public" demo endpoints need keyed throttling; unauthenticated inference is the primary extraction vector
- **Monitor query-pattern anomalies**: high-volume systematic probing, label distribution that mirrors a public dataset, decision-boundary mapping queries
- **Inference-time guardrails**: Llama Guard 3 / Bedrock Guardrails / Azure Content Safety filtering both inputs and outputs

### 7. Adversarial robustness for safety-critical predictive models

For vision, audio, malware classification, fraud detection, anything where evasion has real consequences:

- Evaluate against PGD, AutoAttack, square-attack baselines (IBM ART, AutoAttack lib)
- Adopt **adversarial training** (Madry-style) where robustness is critical
- Use **certified defenses** where the standard requires it (randomized smoothing, interval bound propagation)
- Defense-in-depth: combine model-level robustness with deterministic business rules (a fraud model says "approve" but the rule "amount > $X requires step-up auth" still fires)

### 8. Privacy attacks: membership inference & inversion

- **Differential privacy** for training (Opacus, TF-Privacy) where the model is exposed publicly and was trained on sensitive data
- **Limit overfitting** — high train-vs-test accuracy gap correlates with vulnerability
- **De-duplicate** training corpora — exact-match memorization is highest for repeated documents (Carlini's GPT-2 result)
- For LLMs trained on user data (chat history, support tickets), **redact aggressively** before training, and run **canary insertion + extraction tests**: insert known fake records, query the trained model to see if they emerge

### 9. Continuous red-team and assurance

- Maintain an **adversarial eval suite** updated with new attacks: jailbreaks, prompt injections, evasion samples, extraction probes, leakage canaries
- Run on every checkpoint promotion; block release on regressions
- Tools: Garak, PyRIT, Inspect, Counterfit, plus your own domain-specific probes
- Quarterly external red-team for high-risk / GPAI systems (EU AI Act expectation)

### 10. Governance, logging, and incident response

- Log every inference call (with PII redaction) to a tamper-evident store; retain per data classification & regulatory requirement
- Have a **model recall** plan: ability to roll back to the previous checkpoint within an hour
- Define security ownership for the ML org — not "the AppSec team handles it later"
- Vulnerability disclosure: a `security.txt` / `MODEL_SECURITY.md` describing how researchers report ML-specific vulns and your SLA

## Common Pitfalls

| Pitfall | Why it fails | Fix |
| --- | --- | --- |
| `from_pretrained(..., trust_remote_code=True)` on third-party models | Arbitrary Python executed on download | Vendor + audit code; disable flag in CI lint |
| Loading checkpoints with `pickle` / `torch.load(weights_only=False)` | Pickle opcodes can call any function | `safetensors` only, or `weights_only=True` |
| Public inference endpoint with no auth and no rate limit | Trivially extractable model | Auth + per-key + per-IP throttling + query-pattern detection |
| Training data writable by all data engineers via console | Insider can poison anytime | GitOps PR for training-data manifest; immutable buckets; provenance metadata |
| Hugging Face / GitHub model name pinned to floating tag | Author can replace weights | Pin by `revision=<git-sha>` or local mirror with cosign verification |
| Evaluating only on accuracy benchmarks | Misses adversarial robustness, leakage, hallucination | Add adversarial eval, canary leakage, fairness, refusal-quality tests |
| Treating prompt injection as the only LLM threat | Misses model theft, training-data leakage, supply chain | Cover ATLAS / OWASP ML Top 10 in addition to OWASP LLM Top 10 |
| Watermarking treated as DRM | All known watermarks can be defeated by paraphrase / image processing | Use as forensic signal, not access control |

## Output Format

Produce an **AI / ML Security Review**:

```markdown
# ML Security Review: <model / pipeline>

## 1. Lifecycle map
- Data → train → serialize → register → serve → infer → monitor

## 2. Threat assessment (MITRE ATLAS + OWASP ML Top 10)
| Stage | Threat | Severity | Existing control | Mitigation | Owner |

## 3. Model & data provenance
- Base models, datasets, signing & verification status

## 4. Adversarial robustness eval
- Attack suite, baseline metrics, regressions blocked

## 5. Privacy posture
- DP applied? canary tests run? memorization measured?

## 6. Inference-API hardening
- Auth, rate limit, output perturbation, watermarking, anomaly detection

## 7. Required mitigations before launch
1. ...
2. ...

## 8. Compliance evidence
- EU AI Act Art. 15, NIST AI RMF, sector regs
```

## Worked Example

**Subject**: A SaaS that fine-tunes Llama-3 8B on customer support tickets per tenant and serves a chat API.

| Stage | Finding | Severity | Mitigation |
| --- | --- | --- | --- |
| Data | Customer tickets contain PII; fine-tuning may memorize | High | Presidio redaction pre-training; canary tests post-training; Opacus DP-SGD pilot for highest-tier customers |
| Serialization | Hugging Face base model loaded with `trust_remote_code=True` | Critical | Disable flag; vendor model code; lint blocks the kwarg |
| Registry | Internal MLflow uploads unsigned | High | Add cosign signing in promotion job; verify before serving |
| Inference | Public-tier endpoint allows 5 RPS unauthenticated | Critical | Require API key; tighten to 0.5 RPS for free tier; block on extraction-pattern alerts |
| Inference | Returns full token-level log-probs | Medium | Return top-k=5, rounded to 3 decimals |
| Eval | No adversarial / jailbreak suite in CI | High | Add Garak + promptfoo redteam; block promotion on AS-rate regression |
| Cross-tenant | Single fine-tuned model serves all tenants | Critical | Move to per-tenant adapters (LoRA) so a tenant's data is never in another tenant's serving model |

Result: 4 Critical, 2 High, 1 Medium → cannot launch GA tier until all Criticals closed; Per-tenant LoRA is highest-effort but eliminates the cross-tenant leakage threat class.

## Decision Framework

- **Hosted model API vs. self-hosted weights?** Hosted shifts most ML-supply-chain risk to the vendor (you still own prompt-layer + tool-layer). Self-hosted is preferred when data residency, IP, or vendor lock-in dominates — accept full responsibility for the lifecycle.
- **Single multi-tenant fine-tune vs. per-tenant adapters?** Per-tenant adapters (LoRA) when memorization risk is high or compliance forbids cross-tenant data mixing.
- **Need differential privacy?** Yes when (training data is sensitive) AND (model is publicly queryable) AND (membership inference is in your threat model). Otherwise the utility cost is hard to justify.
- **`trust_remote_code` ever acceptable?** Only for code authored or vendored by your team. Never on third-party model artifacts.
- **Watermark generative outputs?** Yes — low cost, useful for misuse detection and provenance; do not rely on it as a security control.
- **EU AI Act high-risk class applies?** Implement Art. 15 controls (logging, robustness eval, post-market monitoring), perform conformity assessment, register in the EU database.
- **Model artifact distribution channel?** Internal registry with signing + admission control. Avoid pulling at runtime from public Hugging Face in production unless mirrored + verified.

## Authoritative References

- MITRE ATLAS: https://atlas.mitre.org/
- OWASP Machine Learning Security Top 10: https://owasp.org/www-project-machine-learning-security-top-10/
- NIST AI 100-2 e2025 (Adversarial Machine Learning): https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.100-2e2025.pdf
- NIST AI RMF + GenAI Profile (NIST AI 600-1): https://airc.nist.gov/airmf-resources/airmf/
- EU AI Act, Article 15: https://artificialintelligenceact.eu/article/15/
- Carlini et al. — Extracting Training Data from LLMs: https://arxiv.org/abs/2012.07805
- Hugging Face safetensors: https://huggingface.co/docs/safetensors
- PyTorch `weights_only` default change (2.6+): https://pytorch.org/docs/stable/notes/serialization.html
- Protect AI ModelScan: https://github.com/protectai/modelscan
- IBM Adversarial Robustness Toolbox: https://github.com/Trusted-AI/adversarial-robustness-toolbox
- Opacus (DP for PyTorch): https://opacus.ai/
- Microsoft PyRIT: https://github.com/Azure/PyRIT
- NVIDIA Garak: https://github.com/NVIDIA/garak
- Microsoft Counterfit: https://github.com/Azure/counterfit
- C2PA content credentials: https://c2pa.org/
- Sigstore for ML artifacts: https://docs.sigstore.dev/

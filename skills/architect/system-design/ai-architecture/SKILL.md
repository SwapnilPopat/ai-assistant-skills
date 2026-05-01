---
name: ai-architecture
description: Architect production LLM and RAG systems with model gateway, vector retrieval, evals, and guardrails. Use when designing GenAI features that must be safe, observable, and cost-controlled.
---

# AI Architecture

Design LLM-powered systems as deliberate distributed architectures: a model gateway in front, retrieval and tool layers in the middle, evals and guardrails around everything. The goal is reproducible quality, bounded cost, and defensible safety posture.

## Stack Baseline (2026)

| Concern | Recommended |
| --- | --- |
| Model gateway | LiteLLM, Portkey, or AWS Bedrock / Azure AI Foundry routers with provider failover |
| Vector store | pgvector 0.8 on Postgres 17 for <50M vectors; Qdrant 1.12 or Weaviate for >50M / hybrid search |
| Orchestration | LangGraph 0.2+, LlamaIndex Workflows, or DSPy 2.x for typed pipelines |
| Tool/agent protocol | Model Context Protocol (MCP) for tool servers; OpenAI tool-calling / Anthropic tool_use schemas |
| Observability | OpenTelemetry GenAI semantic conventions 1.30+, Langfuse, Arize Phoenix |
| Evals | Promptfoo, Ragas, OpenAI Evals, DeepEval; golden sets versioned in Git |
| Guardrails | NeMo Guardrails, Llama Guard 3, Azure AI Content Safety; OWASP LLM Top 10 (2025) |
| FinOps | Per-tenant token budgets, prompt caching (Anthropic / OpenAI), semantic cache (GPTCache) |

## When to Use
- Designing a new RAG, agent, or copilot feature beyond a prototype.
- Hardening a notebook-grade LLM POC for production traffic and SLOs.
- Selecting between fine-tuning, RAG, tool-calling, or pure prompting.
- Reviewing safety, privacy, and cost posture of an existing GenAI system.

## Prerequisites
- Defined use case, target users, and acceptable error/hallucination budget.
- Access to representative data and a labeled evaluation set (or willingness to build one).
- Clear data classification (PII, regulated, IP) and tenancy boundaries.
- Funded model spend with per-environment quotas.

## Instructions

1. **Frame the problem and quality bar**: Document task type (extractive QA, summarization, agentic workflow), latency SLO, accuracy/grounding target, and failure modes. Pick the simplest pattern that meets it (prompt -> RAG -> tools -> fine-tune -> agent).

2. **Design the reference architecture**: Place a gateway between callers and providers; isolate retrieval and tools as separate services; treat evals and guardrails as first-class components.

   ```mermaid
   flowchart LR
       U[Client / App] --> GW[Model Gateway<br/>auth, routing, caching, budgets]
       GW --> ORCH[Orchestrator<br/>LangGraph / Workflow]
       ORCH --> RET[Retriever<br/>pgvector / Qdrant + BM25]
       ORCH --> TOOL[MCP Tool Servers]
       ORCH --> LLM[LLM Providers<br/>OpenAI / Anthropic / Bedrock]
       ORCH --> GRD[Guardrails<br/>Llama Guard / Content Safety]
       ORCH --> OTel[(OTel GenAI traces)]
       OTel --> EVAL[Eval & Replay<br/>Langfuse / Phoenix]
   ```

3. **Build the retrieval pipeline**: Define chunking (token-aware, structure-aware), embedding model, hybrid search (vector + BM25), reranker (Cohere Rerank 3, bge-reranker-v2), and citation contract returned to the LLM.

4. **Specify the model gateway contract**: One internal API for all providers; enforce auth, per-tenant rate and token budgets, structured logging, prompt cache keys, and provider failover.

   ```yaml
   gateway:
     routes:
       - name: rag-default
         primary: { provider: anthropic, model: claude-sonnet-4.5 }
         fallback: { provider: bedrock, model: anthropic.claude-3-5-sonnet }
         budget: { tokens_per_min: 200000, usd_per_day: 50 }
         cache: { type: semantic, ttl: 3600 }
         guardrails: [pii_redact, llama_guard_3, jailbreak_detect]
   ```

5. **Wire guardrails and safety**: Apply input filters (prompt injection, PII), output filters (toxicity, ungrounded claims), and tool-call allowlists. Map controls to OWASP LLM Top 10 (LLM01 prompt injection, LLM06 sensitive information disclosure, LLM08 excessive agency).

6. **Instrument with OTel GenAI semconv**: Emit `gen_ai.request.model`, `gen_ai.usage.input_tokens`, `gen_ai.usage.output_tokens`, retrieval spans, and tool spans. Attach a `trace_id` to every user-visible response for replay.

7. **Define evals and CI gates**: Maintain a golden set per task; run Ragas (faithfulness, answer relevancy, context precision) and task-specific assertions on every prompt or model change. Block deploys on regression beyond budget.

8. **Plan rollout and FinOps**: Shadow traffic, then canary by tenant; track cost per successful task, cache hit rate, and refusal rate. Define a kill switch and downgrade path (cheaper model, smaller context) under load or incident.

## Common Pitfalls

| Pitfall | Why it bites | Mitigation |
| --- | --- | --- |
| Calling providers directly from app code | No central control of cost, safety, or failover | Mandate the gateway; block provider SDKs at network egress |
| Naive top-k vector search | Irrelevant chunks, hallucinated answers | Add hybrid search + reranker; measure context precision in evals |
| Treating prompts as untracked config | Silent quality regressions, no rollback | Version prompts, datasets, and models together; tie to eval runs |
| Unbounded agent loops | Runaway cost and prompt-injection blast radius | Cap steps, tool allowlist, per-call budget, human-in-the-loop for high-impact tools |
| No grounding citations | Cannot audit or debug answers | Require retriever to return source IDs; include them in responses |
| PII flowing to providers | Privacy and regulatory exposure | Redact at gateway; use regional/private model deployments for regulated data |

## Output Format

Deliver an AI architecture brief containing: use case and SLOs, C4 context + container diagrams, gateway and retrieval contracts, model and embedding choices with rationale, eval plan and golden-set description, guardrail matrix mapped to OWASP LLM Top 10, observability schema, FinOps budgets, and rollout/runbook.

## Authoritative References

- [OWASP Top 10 for LLM Applications (2025)](https://owasp.org/www-project-top-10-for-large-language-model-applications/)
- [OpenTelemetry GenAI semantic conventions](https://opentelemetry.io/docs/specs/semconv/gen-ai/)
- [Model Context Protocol specification](https://modelcontextprotocol.io/specification)
- [Anthropic Engineering: Building effective agents](https://www.anthropic.com/research/building-effective-agents)
- [Ragas evaluation framework](https://docs.ragas.io/)
- [pgvector documentation](https://github.com/pgvector/pgvector)
- [NIST AI Risk Management Framework (AI RMF 1.0)](https://www.nist.gov/itl/ai-risk-management-framework)

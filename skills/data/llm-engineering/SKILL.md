---
name: llm-engineering
description: Build production LLM applications with RAG, prompt engineering, agents, evaluation harnesses, guardrails, and cost/latency control. Use when designing or hardening systems that depend on LLM inference, including chat, search, summarization, and agentic workflows.
source: self
date_added: 2026-04-30
---

# LLM Engineering

Design LLM systems as evaluated, observable, cost-aware software. Treat the model as a non-deterministic component behind a well-tested interface.

## When to Use

- Building or hardening RAG, chat, summarization, classification, extraction, or agentic features.
- Selecting/swapping models across providers (OpenAI, Anthropic, Google, open-weights).
- Adding evals, guardrails, caching, or cost controls.
- Triaging hallucinations, latency, or runaway spend.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Orchestration | LangGraph, LlamaIndex, Pydantic AI, or thin custom layer |
| Vector store | pgvector (default for <10M vectors), Qdrant, Weaviate, Pinecone, Vespa |
| Embeddings | OpenAI `text-embedding-3-large`, Voyage, Cohere, BGE/E5 (open) |
| Eval | promptfoo, OpenAI Evals, Braintrust, LangSmith, Ragas |
| Observability | Langfuse, LangSmith, Helicone, Arize Phoenix |
| Guardrails | NeMo Guardrails, Guardrails AI, Llama Guard, prompt-injection classifiers |
| Caching | Semantic cache (GPTCache) or exact-match Redis |
| Inference | Provider APIs; vLLM/TGI/Ollama for self-host |

## Core Principles

1. **Eval-driven development.** Write evals before prompts. Maintain a versioned dataset of golden cases per task.
2. **Specify the contract.** Use structured output (JSON schema, function calling, Pydantic) — never parse free text.
3. **Retrieval before generation.** For knowledge tasks, prefer RAG over fine-tuning. Tune retrieval (chunking, reranking, query rewriting) before prompts.
4. **Smallest model that passes evals.** Latency and cost compound; don't default to the largest.
5. **Determinism where you can.** `temperature=0` for extraction/classification; seed where supported.
6. **Defense in depth.** Input validation, prompt-injection filtering, output validation, allow-listed tools, rate limits.
7. **Observe everything.** Log prompts, responses, retrieved context, token counts, latency, cost — with PII redaction.
8. **Versions are first-class.** Prompts, retrieval configs, and models are tracked artifacts; deployments are immutable.

## Anti-Patterns

- "Just add another instruction" instead of fixing retrieval or schema.
- Stuffing entire documents into context without chunking/reranking.
- Trusting model output for security decisions, SQL, or arbitrary code execution without sandboxing.
- Free-text outputs parsed with regex.
- No eval suite -> "vibes-based" prompt iteration.
- Ignoring prompt injection on tool-using agents (especially with web/file access).
- Single-model lock-in with no abstraction layer.

## RAG Quality Levers (in order)

1. **Chunking strategy** (semantic, structural, sliding window with overlap).
2. **Embedding model** quality and domain fit.
3. **Hybrid retrieval** (BM25 + dense) and **reranking** (Cohere Rerank, BGE-reranker).
4. **Query rewriting / HyDE / multi-query** for under-specified queries.
5. **Metadata filtering** (source, date, permissions) before vector search.
6. **Context compression** to fit budget without losing key facts.
7. **Prompt and answer schema** last.

## Agent Guardrails

- Tools are explicitly allow-listed; each tool validates its own inputs.
- Hard step/tool-call/token budget per request with circuit breaker.
- Plan-then-act with human approval for irreversible actions.
- Separate the system prompt from user/tool content; never let tool output rewrite system instructions.
- Treat all retrieved/tool content as untrusted (prompt-injection vector).

## Quality Gates Before Production

- Eval suite passes thresholds on golden dataset (accuracy, faithfulness, citation correctness for RAG).
- Red-team prompt-injection and jailbreak suite.
- p50/p95 latency and $/request measured under realistic load.
- PII redaction verified in logs.
- Fallback path defined (model down, timeout, low-confidence answer).
- Cost alerts and per-tenant rate limits in place.

## References

- OpenAI: https://platform.openai.com/docs/guides/prompt-engineering
- Anthropic prompt engineering: https://docs.anthropic.com/claude/docs/prompt-engineering
- Lilian Weng — LLM Powered Autonomous Agents
- Ragas (RAG evals): https://docs.ragas.io/
- OWASP Top 10 for LLM Applications: https://owasp.org/www-project-top-10-for-large-language-model-applications/

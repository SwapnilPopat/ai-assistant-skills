---
name: llm-cost-optimization
description: Reduce production LLM spend through model routing, prompt caching, batching, distillation, and observability — without sacrificing quality. Use when LLM bills outpace value, scaling a GenAI feature, or running a cost review on an AI product.
source: self
date_added: 2026-05-01
---

# LLM Cost Optimization

Most LLM bills can be cut 40-80% with no quality loss. The wins compound: cheaper calls → faster iteration → better product.

## When to Use

- Monthly LLM spend is now a line item leadership asks about.
- A single feature dominates cost (usually: chat history, RAG, agents).
- Planning to scale traffic 10x and the unit economics don't survive.
- Pre-launch cost modelling for a new GenAI feature.
- Annual vendor renewal or model-switch evaluation.

## Cost Levers, Ranked by Typical Impact

1. **Model fit** — using the right-sized model for each call (often 10-30x).
2. **Prompt caching** — reusing static prefixes (often 2-10x on input cost).
3. **Context discipline** — sending less per call (often 2-5x).
4. **Output discipline** — shorter, structured outputs (often 1.5-3x).
5. **Batch / async APIs** — for non-interactive workloads (~50% off).
6. **Caching responses** — semantic + exact-match cache for repeated queries.
7. **Distillation / fine-tuning** — replace frontier model on a narrow task.
8. **Self-hosting** — only at high, steady volume with ops capacity.

Work top-down. Don't self-host before you've fixed your prompts.

## Model Routing

Not every call deserves the best model. Route by task class:

| Task | Typical model tier |
| --- | --- |
| Classification, extraction, routing itself | Smallest capable model |
| Summarization, simple Q&A | Mid tier |
| Code generation, multi-step reasoning, agents | Frontier |
| Embeddings | Cheapest viable embedding model |

Implementation: a small classifier (or rules) decides the tier; fall back up on low-confidence outputs. Log accuracy per tier to detect regressions.

## Prompt Caching

- Put stable content at the **front**: system prompt → tools → conventions → references → user input.
- Mark cache breakpoints explicitly where the provider supports it (Anthropic).
- Keep cached prefixes alive by reusing them within the TTL window (often 5 min).
- For agent loops, the tool list and system prompt should be byte-identical across calls.
- Measure cache hit ratio. < 50% on repeat workflows means the prefix is unstable.

## Response Caching

- **Exact-match cache** for deterministic prompts (`temperature=0` + same input).
- **Semantic cache** (embedding similarity) for user-facing Q&A with paraphrases.
  - Set a high similarity threshold (e.g., 0.95) — false hits are worse than misses.
  - Invalidate on data updates that change the answer.
- Cache the *normalized* prompt, not raw user input.

## Batching

- Anthropic Message Batches, OpenAI Batch API, Vertex Batch — typically ~50% discount, 24h SLA.
- Use for: nightly enrichment, eval runs, backfills, offline summarization.
- Not for: interactive UX.

## Output Cost Control

- Pin a structured output schema (JSON, function call). Free-text answers are the most expensive.
- Set realistic `max_tokens`.
- Stream + cancel: stop generation when downstream consumer has what it needs.
- For long generations, ask for an outline first, expand sections on demand.

## Distillation and Fine-Tuning

Worth it when:
- A narrow, high-volume task (>~100k calls/month) currently runs on a frontier model.
- You have or can collect ~1k+ high-quality input/output pairs.
- The task is stable; spec changes weekly will eat the savings.

Workflow: log frontier outputs → curate → fine-tune a small model → A/B vs the original on real traffic → promote when quality is within tolerance.

## Self-Hosting

Only consider when:
- Sustained throughput justifies a GPU fleet (rule of thumb: > $20k/month API spend on a single workload).
- You have MLOps capacity for serving, autoscaling, evals, and security patches.
- Latency, data residency, or customization requirements rule out hosted APIs.

Otherwise, hosted APIs win on TCO once you include ops, capacity headroom, and model upgrades.

## Observability for Cost

Per call, log:
- Model + version
- Input tokens / cached input tokens / output tokens
- Latency
- $ cost (compute from a pricing table you control)
- Task type / route
- Outcome (success, retry, fallback, user accepted)

Build one dashboard: **cost per successful task by feature**. That single number drives the right conversations.

## Budgets and Guardrails

- Per-tenant and per-feature rate limits.
- Hard ceilings on tokens per request and per session.
- Circuit breakers when per-user spend exceeds a threshold.
- Alerts on cost-per-task regressions, not just total spend.
- Cost shown to engineers in PR previews when prompts change.

## Quick Wins Checklist

- [ ] Cheapest viable model on each task type, with logged accuracy
- [ ] Prompt caching enabled, hit ratio > 50%
- [ ] System prompt is byte-stable across calls
- [ ] Batch API used for all non-interactive workloads
- [ ] Response cache for deterministic / repeated queries
- [ ] `max_tokens` set everywhere; structured outputs where possible
- [ ] Cost-per-successful-task dashboard exists per feature
- [ ] Per-user / per-tenant spend caps in place

## Anti-Patterns

- Defaulting every call to the most expensive model "to be safe".
- Optimizing the prompt without enabling caching — leaves 5x on the table.
- Caching responses without an invalidation strategy.
- Self-hosting before fixing prompts and routing.
- Tracking total spend only, with no per-feature attribution.
- Fine-tuning on a moving target.
- Letting agent loops run unbounded with no token ceiling.

## References

- Anthropic, OpenAI, Google pricing and prompt-caching docs
- "FrugalGPT" — Chen et al. (cascading + routing for LLM cost reduction)
- OpenAI Batch API, Anthropic Message Batches docs
- Related skills: `token-efficient-prompting`, `context-window-management`, `ai-architecture`, `finops`

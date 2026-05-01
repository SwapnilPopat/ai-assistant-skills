---
name: context-window-management
description: Manage the context provided to AI coding agents so they answer accurately while consuming the fewest tokens. Use when sessions get slow, agents lose track of earlier turns, retrieval pulls in junk, or you are designing a RAG / agent loop.
source: self
date_added: 2026-05-01
---

# Context Window Management

The context window is finite, expensive, and degrades with size. Treat it like RAM, not disk.

## When to Use

- Agent answers contradict files it was just shown ("lost in the middle").
- Token usage per task is rising while task complexity isn't.
- RAG pipeline retrieves 20 chunks when 3 would do.
- Long-running agent sessions slow down or get incoherent.
- Designing a coding-agent harness, RAG system, or multi-turn assistant.

## Mental Model

| Layer | Lifetime | Optimize for |
| --- | --- | --- |
| System prompt | Every call | Stability + cache hits |
| Reference material (schemas, conventions) | Session | Compactness, dedup |
| Task context (files, data) | Single task | Precision over recall |
| Scratch / chain-of-thought | Single call | Stripped from history once done |
| Chat history | Multi-turn | Summarize aggressively |

If a token doesn't change the next answer, it shouldn't be in the window.

## Selection Strategies

- **Lazy loading.** Give the agent a file index + a `read_file` tool; don't pre-load everything.
- **Symbol-level retrieval.** Pull the function under edit + signatures of its callers, not whole files.
- **Diff-context, not full-file context.** For PR review: send the diff plus N lines around it.
- **Top-k with a quality floor.** RAG should drop chunks below a similarity threshold rather than always returning k.
- **Deduplicate.** Two near-identical chunks waste tokens and confuse the model.

## Compression Techniques

| Technique | Use when |
| --- | --- |
| Summarization | Chat history older than the last 3-5 turns |
| Outlining | Long docs — keep headings + key sentences |
| Schema-only | Tables/APIs — send columns/types, not rows |
| Reference IDs | Repeat entities — assign short IDs, define once |
| Code skeletonization | Send signatures + docstrings, drop bodies |
| Lossy formats | Strip Markdown, comments, blank lines from data payloads |

## Ordering for Cache Hits

Anthropic, OpenAI, and Google cache prompt prefixes. Order context **stable → volatile**:

```
1. System prompt (never changes)
2. Tool definitions (rarely change)
3. Project conventions / style guide (per-project)
4. Retrieved references (per-task)
5. User message (per-call)
```

A reorder that keeps the first 1-3 stable can drop input cost 50-90% on repeat calls.

## Agent-Loop Hygiene

- Cap tool-call depth and total tool tokens per task.
- After each tool call, drop raw tool output once a summary is extracted.
- Keep an explicit "working memory" note the agent rewrites, instead of re-deriving state from history.
- Detect loops (same tool + same args) and break.
- Compact history at known checkpoints (task boundaries), not mid-thought.

## RAG-Specific Rules

- Chunk by semantic unit (function, section), not fixed token count.
- Store metadata (path, symbol, version) — lets you filter before vector search.
- Hybrid search (BM25 + vector) usually returns fewer, better chunks than vector alone.
- Re-rank top 50 → keep top 5. Cheaper re-rankers pay for themselves in saved generation tokens.
- Cite sources with short IDs, not full paths repeated per chunk.

## Long-Context Caveats

- Models lose accuracy in the middle of very long contexts ("needle in a haystack" only works for verbatim recall).
- Doubling context rarely doubles useful information; often it doubles distraction.
- Long context defeats prompt caching if the volatile portion balloons.
- Latency scales roughly linearly with input tokens — UX degrades before cost does.

## Measuring

- Tokens per task, broken down: system / tools / retrieved / history / user / output.
- Cache hit ratio (most providers expose this).
- Retrieval precision: of N chunks sent, how many were referenced in the answer?
- "Lost-in-the-middle" check: periodically ask the agent to recall something from early context.

## Quick Wins Checklist

- [ ] System prompt + tool defs are stable and at the top
- [ ] Retrieval returns ≤ 5 chunks for typical queries
- [ ] Chat history > 10 turns is summarized
- [ ] Tool outputs are summarized before being kept in history
- [ ] Files are loaded on demand, not preloaded
- [ ] Cache hit ratio is measured and > 50% on repeat workflows

## Anti-Patterns

- Stuffing the entire repo into context "just in case".
- Re-embedding the full codebase on every change instead of incrementally.
- Returning fixed top-k from RAG regardless of relevance.
- Letting tool outputs (huge JSON, logs, HTML) accumulate in history untouched.
- Using max-context windows as a substitute for retrieval.
- Putting per-call user data before the cacheable prefix.

## References

- "Lost in the Middle: How Language Models Use Long Contexts" — Liu et al., 2023
- Anthropic, OpenAI, Google prompt-caching docs
- Related skills: `token-efficient-prompting`, `llm-cost-optimization`, `ai-architecture`

---
name: rag-pipeline-design
description: Design and tune Retrieval-Augmented Generation pipelines that return grounded, cited answers with controllable cost. Use when building document Q&A, search assistants, support bots, or any feature where the model must answer over a corpus.
source: self
date_added: 2026-05-01
---

# RAG Pipeline Design

Most "the LLM is wrong" complaints are retrieval problems, not model problems. Fix retrieval first.

## When to Use

- Answers must come from a known corpus, not the model's parametric memory.
- Corpus changes more often than fine-tuning cycles allow.
- Compliance requires citations and reproducibility.
- Hallucinations are unacceptable for the use case (legal, medical, internal docs).
- Token bills dominated by stuffing entire documents into context.

## Pipeline Stages

```
ingest → chunk → embed → index → (query rewrite) → retrieve → rerank → assemble → generate → verify → cite
```

Tune in this order. Skipping the early stages and "fixing it in the prompt" wastes weeks.

## Ingestion

- Parse the source faithfully (PDFs: layout-aware parsers; HTML: strip nav/footer; code: AST-aware).
- Preserve structure: headings, tables, lists, code fences, page numbers.
- Capture metadata: source URL/path, title, section, author, last-modified, ACL group, version.
- Detect duplicates (content hash + near-duplicate detection); drop or merge.
- Normalize encoding/whitespace once, here — not in retrieval.

## Chunking

| Strategy | When |
| --- | --- |
| Structural (heading-based) | Markdown, HTML, code, well-formed docs |
| Semantic (embedding similarity boundaries) | Long prose, transcripts |
| Sliding window with overlap | Last resort for unstructured text |
| Late chunking (embed full doc, then split) | Long-context models, expensive but high-quality |

Defaults: 200-800 tokens per chunk, 10-20% overlap. Always store the chunk's parent doc + position.

## Embeddings

- Pick the cheapest model that hits your eval target. Re-embedding is expensive — choose carefully once.
- Match the embedding model's intended task: asymmetric (query vs doc) models exist; use them.
- Use Matryoshka / dimension truncation when the embedder supports it; halves vector store cost.
- Track `embedding_model_version` per vector; never mix versions in one index.

## Indexing

- Vector index alone is rarely enough; pair with BM25 / full-text.
- Store metadata as filterable fields (source, date, tenant, ACL).
- Apply ACL filters **before** vector search, not after — security and cost.
- For large corpora, partition by tenant or domain to keep search small.

## Query Rewriting

The user query is rarely the right retrieval query.

- **Expansion**: paraphrase / generate synonyms / add domain terms.
- **HyDE**: have the LLM draft a hypothetical answer; embed that; search with it.
- **Multi-query**: generate N reformulations; union results.
- **Decomposition**: split multi-hop questions into sub-queries, retrieve per sub-query.
- **Conversation rewrite**: collapse chat history into a self-contained query.

Cheap models do this fine. Cache rewrites by `hash(user_query + recent_history)`.

## Retrieval

- Hybrid (BM25 + vector) consistently beats vector-only on real corpora.
- Pull more than you'll use (top 50-100), then rerank to top 3-10.
- Filter by metadata first (tenant, ACL, date) — narrows the search space and enforces security.
- Diversify with MMR or cluster-based selection if results are near-duplicates.

## Reranking

- A cross-encoder reranker (Cohere Rerank, BGE-reranker, Voyage rerank) is the single highest-ROI quality lever after hybrid search.
- Reranker on 50 → keep top 5 typically beats raw top-50 from any embedder.
- Cost is small relative to the generation it enables.
- Cache rerank scores by `hash(query, doc_id)`.

## Context Assembly

- Order matters: most relevant first **and** last (LLMs lose the middle).
- Include the metadata the model needs to cite: short ID, title, page/section.
- Strip boilerplate (headers, footers, repeated nav) — they crowd the context.
- Cap total retrieved tokens; don't let one long chunk eat the budget.
- Tag chunk boundaries clearly (e.g., `<chunk id="42">…</chunk>`).

## Generation Prompt

Mandate:
- Answer **only** from provided context; if not present, say "I don't know."
- Cite chunk IDs inline (`[42]`).
- Use structured output when downstream code consumes the answer.
- Quote verbatim only when faithfulness matters (legal, policy).

Forbid:
- Inventing sources or extending facts.
- "Based on my training data..." escape hatches.

## Verification (post-generation)

- **Citation check**: every claim has at least one valid chunk ID; broken IDs trigger regen or "uncited" badge.
- **Groundedness score** (LLM-as-judge or NLI model): does the chunk actually support the claim?
- **Refusal handling**: surface "no answer in corpus" cleanly; don't hide it.
- **PII / safety filters** on the output.

## Evaluation

Build a labeled set per task (≥ 100 Q + ground-truth chunk IDs + reference answers).

Metrics, in order of usefulness:
1. **Retrieval recall@k** — does the right chunk appear in top-k?
2. **Answer faithfulness** — claims supported by retrieved context?
3. **Answer correctness** — matches reference?
4. **Citation precision** — cited chunks actually used?
5. **Latency, cost per answer.**

Run on every prompt/model/index change. CI gate on regression > X%.

## Operational Concerns

- **Incremental indexing**: re-embed only changed/new chunks; keep a content-hash table.
- **Versioned indexes**: deploy new embedding model behind a flag, dual-write, A/B, then cut over.
- **ACL drift**: re-check permissions at query time; don't trust index-time ACLs alone.
- **Stale content**: TTL or webhook-driven invalidation; surface "last updated" to users.
- **Cost monitoring**: tokens per answer, $ per answer, $ per active user.

## Anti-Patterns

- One giant chunk = whole document; embeddings become useless.
- Vector-only search on a small or jargon-heavy corpus.
- Returning fixed top-k regardless of relevance score.
- Skipping the reranker "to save latency" — usually pays for itself.
- "Just put more in context" instead of better retrieval.
- No eval set; tuning by anecdote.
- Mixing embedding model versions in one index.
- Trusting the LLM to cite when the prompt didn't enforce a schema.
- Logging full chunks + queries with PII for "debugging."

## Quick Wins Checklist

- [ ] Hybrid (BM25 + vector) retrieval
- [ ] Cross-encoder reranker on top-50 → top-5
- [ ] Metadata filters applied pre-search (incl. ACL)
- [ ] Query rewriting for chat / multi-hop
- [ ] Structured citations enforced via output schema
- [ ] Faithfulness eval + CI regression gate
- [ ] Incremental re-embedding with content hashes
- [ ] Per-answer cost and latency tracked

## References

- "Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks" — Lewis et al., 2020
- Anthropic "Contextual Retrieval" (2024)
- Cohere, Voyage, BGE reranker docs
- Ragas, promptfoo, Langfuse eval/observability docs
- Related skills: `llm-eval-harness`, `tool-use-design`, `prompt-injection-defense`, `llm-engineering`, `context-window-management`, `prompt-caching-patterns`

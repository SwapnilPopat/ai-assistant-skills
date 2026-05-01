---
name: llm-eval-harness
description: Build a lightweight, CI-integrated eval harness for LLM features so prompt/model/index changes ship with measured quality, not vibes. Use when you have no evals, are afraid to change prompts, or need to defend a model downgrade.
source: self
date_added: 2026-05-01
---

# LLM Eval Harness

You cannot optimize, downgrade, refactor, or even safely upgrade an LLM feature without evals. They pay for themselves the first time they catch a regression.

## When to Use

- Building any LLM feature that ships to users.
- Considering a model swap, prompt rewrite, or RAG re-tune.
- Cost-optimization work (you need evidence quality is preserved).
- Regression debugging: "it used to work."
- Vendor-agnostic procurement decisions.

## What "Eval" Means Here

A reproducible measurement of one feature's quality on a frozen dataset, run on every change, with a pass/fail signal.

This is **not**: leaderboards, vibes, or one-off prompt playgrounds.

## Build Order

1. **Pick one feature.** Don't try to evaluate "the whole product" first.
2. **Define success.** A short rubric: what makes a good answer for this feature?
3. **Collect 30-100 cases.** Real prompts beat synthetic ones. Stratify by difficulty / type.
4. **Label them.** Reference answers, expected tool calls, expected retrieval hits — whatever applies.
5. **Pick scorers.** See below. Start with cheap deterministic checks; add LLM-as-judge where needed.
6. **Wire to CI.** Run on every PR that touches prompts, tools, retrieval, or model config. Block on regression.
7. **Iterate the dataset.** When prod fails, add the case. The set is a living asset.

## Dataset Design

- **Coverage**: easy (smoke), typical (most traffic), hard (edge cases), adversarial (jailbreaks, ambiguity).
- **Stratify** so a 5% regression on hard cases isn't masked by 95% easy passes.
- **Versioned**: `dataset_v1.jsonl` — never edit in place; new version = new file.
- **Anonymized**: scrub PII before checking in. Never commit production user data raw.
- **Each case**: `{ id, input, context?, reference?, expected_tools?, tags[], notes? }`.
- Aim for **100-500** cases for a single feature. More is rarely worth it; better cases beat more cases.

## Scorers, Cheapest First

| Scorer | Cost | Use for |
| --- | --- | --- |
| Exact / regex / schema match | ~0 | Classification, extraction, structured output, tool name |
| Numeric tolerance | ~0 | Math, counts, scores |
| String similarity (Levenshtein, ROUGE, BLEU) | ~0 | Translations, near-verbatim outputs |
| Embedding similarity to reference | cheap | Paraphrased correctness |
| Rule-based ("must cite", "must mention X", "no PII") | ~0 | Format & safety invariants |
| Retrieval recall@k | cheap | RAG retrieval quality |
| LLM-as-judge with rubric | $$ | Open-ended writing, reasoning |
| Pairwise preference (A vs B judge) | $$ | Comparing two prompt/model variants |
| Human review | $$$$ | Calibrating LLM judges; final gate for high-risk features |

Compose them. A test typically runs 2-4 scorers; the case passes only if all pass.

## LLM-as-Judge, Done Right

- Use a **different** (often stronger) model than the one being evaluated.
- Provide a strict rubric with examples; ask for a structured output (`{ score: 1-5, rationale, pass: bool }`).
- Pairwise A/B judges are more reliable than absolute scores.
- Calibrate against ~30 human-labeled cases; report judge-vs-human agreement (Cohen's κ).
- Beware self-preference bias: a model judging its own outputs scores them higher.
- Re-calibrate when the judge model changes.

## Metrics That Matter

- **Pass rate** overall and per stratum.
- **Regression delta**: change vs. baseline on the same dataset.
- **Cost per case**, **latency p50/p95** — quality without these is half the picture.
- **Variance**: run each case ≥ 3 times when `temperature > 0`; report mean + stddev.
- **Coverage trend**: are we adding cases for new failure modes?

## CI Integration

```
on: pull_request affecting [prompts/, tools/, rag/, models.yaml]
steps:
  - run evals on changed feature(s) only (not the whole suite — too slow)
  - compare to baseline (last green main)
  - fail if pass-rate regression > X% OR cost regression > Y% OR latency p95 regression > Z%
  - post a comment with diff: per-case pass/fail vs baseline
```

- Cache LLM calls by `hash(prompt + model + temperature + seed)` so re-runs are cheap.
- Run nightly full-suite on `main`; PRs run only the impacted slice.
- Use the **batch APIs** (Anthropic, OpenAI, Vertex) for nightlies — ~50% cheaper.

## Online Evals

Offline evals catch most regressions; online evals catch the rest.

- Sample 1-5% of prod traffic to a judge model or human queue.
- Track rolling pass rate; alert on drift.
- User feedback (thumbs, edits, regenerates) is a free, weak label — feed it back into the dataset.
- Mine failures into the offline eval set.

## Prompt and Config as Code

- Prompts in version control, with templates parameterized cleanly.
- Each release pins: prompt version, model + version, retrieval config, tool versions.
- Eval results stored alongside the release — auditable forever.
- A/B in prod by config flag, not by deploying multiple branches.

## Tooling

- **promptfoo** — fast, language-agnostic, great for CI.
- **Braintrust** — hosted, scoring + experimentation.
- **LangSmith / Langfuse** — observability + eval datasets sourced from traces.
- **OpenAI Evals**, **Inspect**, **DeepEval**, **Ragas** — domain-specific helpers (RAG, agents).
- **Custom Python harness** — often enough; your scorers are domain logic anyway.

Pick one. Don't yak-shave; the dataset matters more than the framework.

## Anti-Patterns

- "We'll add evals later" — you won't.
- One giant suite with no stratification; can't tell what regressed.
- Editing the dataset in place — invalidates all historical comparisons.
- Single LLM-as-judge with no human calibration; the judge has its own biases.
- `temperature=0` in prod, `temperature=1` in evals (or vice versa).
- Evals that don't run in CI; they decay within weeks.
- Optimizing for the eval set (Goodhart) — refresh and rotate adversarial cases.
- Treating cost/latency as separate from quality — they are quality from the user's POV.

## Quick Wins Checklist

- [ ] One feature has a 50-200 case versioned dataset
- [ ] Mix of deterministic + LLM-as-judge scorers
- [ ] Judge calibrated against ~30 human labels (κ reported)
- [ ] CI runs on PRs touching prompts/tools/RAG; gates on regression
- [ ] Cost + latency tracked per case
- [ ] Nightly full-suite via batch API on main
- [ ] Online sampling pipeline with feedback flow back to dataset
- [ ] Prompts/configs/models pinned per release

## References

- "Holistic Evaluation of Language Models (HELM)" — Liang et al.
- Ragas (RAG evaluation), promptfoo, Braintrust, Langfuse, LangSmith docs
- Anthropic, OpenAI evaluation guides (2024-2026)
- Related skills: `rag-pipeline-design`, `tool-use-design`, `agent-architecture-patterns`, `llm-cost-optimization`, `model-routing-cascade`, `llm-engineering`

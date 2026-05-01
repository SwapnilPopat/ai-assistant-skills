---
name: competitive-analysis
description: Run a JTBD-anchored competitive analysis across direct, indirect, and aspirational rivals to surface differentiation, not feature parity.
---
# Competitive Analysis
A disciplined teardown that maps the competitive field to *jobs* customers hire for, then converts gaps into strategic bets.

## When to Use
- Entering a new market, segment, or category.
- Pre-brief for a new product, redesign, or repositioning.
- Roadmap is drifting toward feature-matching incumbents.
- Sales/PM keep losing deals to a specific rival.
- Annual strategy refresh or board narrative.
- Validating an opportunity surfaced by discovery research.

## Stack Baseline (2026)
| Layer | Tool / Framework |
|---|---|
| Job framing | Christensen JTBD, Switch interviews |
| Positioning | Strategyzer Value Proposition Canvas, Business Model Canvas |
| Landscape | Wardley Mapping (value chain × evolution) |
| Heuristics | Nielsen 10, WCAG 2.2, Core Web Vitals |
| Synthesis | SWOT, 2×2 positioning, feature matrix |
| Workspace | FigJam / Miro boards, Notion/Coda registry |
| Evidence | Similarweb, App Annie, G2/Capterra, Reddit, support transcripts |

## Prerequisites
- A defined customer segment and the *job-to-be-done* under study.
- 5-12 candidate competitors classified by type.
- Access to live products (trial accounts), pricing, and at least one recorded user session per top rival.
- Stakeholder agreement on decision the analysis will inform.

## Instructions
1. **Frame the job.** Write the JTBD: `When ___, I want to ___, so I can ___`. All comparison is anchored here, not on category labels.
2. **Classify rivals** into three buckets:
   - *Direct* — same job, same segment.
   - *Indirect* — same job, different solution shape (e.g., spreadsheets vs SaaS).
   - *Aspirational* — best-in-class from adjacent domains worth borrowing from.
3. **Build the feature matrix** (rows = capabilities tied to job steps; columns = rivals; cells = ✅ / partial / ❌ + 1-line evidence link). Cap at 20 rows; collapse trivia.
4. **Run a heuristic + accessibility pass** on each top rival (Nielsen 10, WCAG 2.2 AA, CWV). Score 1-5 with a one-sentence rationale per heuristic. Capture screenshots in the artifact.
5. **Plot a 2×2 positioning map** on the two axes that matter to the customer's choice (e.g., depth-of-control × time-to-value). Mark white space.
6. **Wardley map** the value chain for each leader to see where commoditization is headed and where moats live.
7. **SWOT per top rival** (Strengths/Weaknesses internal; Opportunities/Threats external-to-us). Synthesize one cross-rival SWOT for *our* product.
8. **Translate to bets.** For each gap, write: opportunity statement, JTBD step it serves, evidence, hypothesis, and a *kill criterion*. Reject any bet that is only "match competitor X."
9. **Decision memo** (≤2 pages): recommended bets, what we will *not* do, review date.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Feature-parity trap | Reduces strategy to copying; erodes differentiation | Anchor every comparison to the JTBD, not the feature list |
| Comparing only direct rivals | Misses substitutes that actually win the job | Force one indirect + one aspirational per study |
| Snapshot with no re-review | Landscape rots in 6 months | Set a quarterly refresh and an owner |
| Heuristic scores without evidence | Becomes opinion theater | Require screenshot + 1-line rationale per score |
| "Strengths" that are table stakes | Inflates the rival, paralyzes team | Distinguish hygiene factors from differentiators |
| One-analyst echo chamber | Confirmation bias | Pair-review SWOT with PM + sales |

## Output Format
- `competitive-analysis.md` decision memo (problem, JTBD, method, top 3 findings, recommended bets, non-goals, review date).
- `feature-matrix.csv` (rivals × capabilities).
- FigJam/Miro board: positioning 2×2, Wardley map, SWOTs, screenshots.
- `evidence/` folder: dated screenshots, pricing snapshots, transcript quotes with source URL.

## Authoritative References
- Strategyzer — Value Proposition & Business Model Canvas: https://www.strategyzer.com/library
- Simon Wardley — Wardley Mapping: https://learnwardleymapping.com/
- Clayton Christensen — Jobs to Be Done: https://hbr.org/2016/09/know-your-customers-jobs-to-be-done
- Nielsen Norman Group — Competitive Usability Evaluations: https://www.nngroup.com/articles/competitive-usability-evaluations/
- April Dunford — Obviously Awesome (positioning): https://www.aprildunford.com/obviously-awesome

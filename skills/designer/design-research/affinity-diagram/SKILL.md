---
name: affinity-diagram
description: Synthesize qualitative research into themes and insights using the KJ affinity method. Use to converge interview, observation, or survey data into prioritized, evidence-backed insight statements.
source: NN/g, Jiro Kawakita (KJ method)
---

# Affinity Diagram

Move from raw qualitative data to prioritized, evidence-backed insight statements via bottom-up clustering.

## When to Use
- Synthesizing 6+ interviews, diary entries, or open-ended survey responses.
- Converging a research download workshop into shared themes across a cross-functional team.
- Pre-work for journey maps, opportunity solution trees, or persona refinement.
- **When NOT to use**: very small samples (<3 sessions) — code directly. Quantitative data — use descriptive stats, not affinity.

## Stack Baseline (2026)
| Need | Tool / Standard |
|---|---|
| Whiteboard clustering | FigJam, Miro |
| Repository + tagging | Dovetail, Condens |
| Transcription | Otter.ai, Whisper |
| AI-assisted clustering | Dovetail Magic, Condens AI — verify every cluster against source quotes; never ship un-reviewed |
| Method reference | NN/g "Affinity Diagramming", KJ method (Kawakita) |
| Compliance | GDPR — pseudonymize transcripts before upload to AI tools; honor participant consent scope |

## Prerequisites
- Cleaned transcripts or notes with stable participant IDs (P01..Pn).
- Research questions written down — they anchor the "so what?" of every theme.
- 2-4 hours uninterrupted; pair with a second analyst to reduce single-rater bias.

## Instructions
1. **Atomize**: extract one observation per sticky. Format: `[P03] "exact quote or tight paraphrase" — context`. Target 8-15 stickies per session.
2. **Silent sort (round 1)**: cluster by gut similarity, no labels. Resist categorizing by your interview question — cluster by the user's underlying behavior, belief, or job.
3. **Label clusters (round 2)**: write theme labels as full sentences, not nouns. Use *"Users distrust AI suggestions when the source isn't visible"* — not *"Trust"*.
4. **Roll up to themes**: 3-7 top-level themes max. More than that is granularity, not signal; collapse or split until the set explains the data.
5. **Write insight statements**: `Insight: <behavior or belief>. Evidence: P02, P05, P09 (n=3/8). Implication: <design or research action>. Confidence: H/M/L.`
6. **Tag tensions and outliers**: contradictions are signals, not noise — capture them as separate insights, do not average them away.
7. **Prioritize**: score Impact × Confidence; flag the top 3 insights for the readout, with linked evidence.
8. **Peer review**: a second researcher re-clusters 20% of stickies blind; reconcile disagreements before publishing.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Clustering by interview question | Recreates your script, not user reality | Hide question context; sort blind |
| Single-rater synthesis | Confirmation bias goes unchecked | Pair-sort or peer review clusters |
| Vague theme labels ("Onboarding") | Hides the insight | Force verb + object sentence |
| Trusting AI clusters at face value | LLMs hallucinate themes and drop nuance | Spot-check 20% of stickies per cluster against source |
| Counting frequency only | Rare ≠ unimportant (severe pain, edge persona) | Weight by impact, not just count |
| No traceability to source | Stakeholders can't audit findings | Keep sticky → quote → participant ID linkage |

## Output Format
- Hierarchy: theme → cluster → labeled insight statement, each with evidence IDs and confidence.
- Linked board (FigJam / Dovetail) for traceability back to verbatim quotes.
- Top-3 prioritized insights with recommended next action and owner.
- Open questions / research gaps surfaced during synthesis.

## Authoritative References
- https://www.nngroup.com/articles/affinity-diagram/
- https://www.nngroup.com/articles/thematic-analysis/
- https://dovetail.com/research/affinity-diagram/
- https://researchops.community/
- https://www.iso.org/standard/77520.html

---
name: empathy-map
description: Build an evidence-backed empathy map (Says/Thinks/Does/Feels + Pains/Gains) and link it to a Job-to-Be-Done. Use to align teams on a user segment without reverting to stock-photo personas.
source: Dave Gray (XPLANE), NN/g
---

# Empathy Map

Externalize what research tells us about a user — quoted, inferred, observed, felt — and convert it into design implications.

## When to Use
- Aligning a cross-functional team after a research round, before ideation.
- Lightweight alternative to a full persona when behavior is what matters.
- Input to a Job-to-Be-Done statement or journey map.
- **When NOT to use**: zero research available (do not invent quadrants), or as a substitute for primary research.

## Stack Baseline (2026)
| Need | Tool / Standard |
|---|---|
| Collaborative canvas | FigJam, Miro (use Dave Gray's updated 2017 template) |
| Source repository | Dovetail, Condens — link each sticky to a tagged quote |
| Transcription | Otter.ai, Whisper |
| AI assistance | Draft only; reject any quadrant entry without a traceable source |
| Method | NN/g "Empathy Mapping", Gray's Empathy Map Canvas |
| Compliance | GDPR pseudonymization; share only redacted quotes externally |

## Prerequisites
- Cleaned research data: transcripts, observation notes, support tickets, or analytics annotations.
- One named segment or persona scope per map (do not mix segments).
- 60-90 min workshop slot with researcher + 2-4 cross-functional participants.

## Instructions
1. **Frame the WHO + GOAL**: top of canvas — *"[Segment] trying to [goal] in [context]."* Without this, quadrants drift.
2. **Says** (verbatim): pull direct quotes with participant ID. Min 3, max 8.
3. **Thinks** (inferred): beliefs/concerns derived from behavior; mark each as inferred and cite the source it was inferred from.
4. **Does** (observed): concrete actions and workarounds — verbs, not adjectives. *"Screenshots dashboards into Slack"* not *"Communicates a lot"*.
5. **Feels** (emotional): name the emotion and the trigger. *"Anxious when audit log is delayed"* — not just *"Frustrated"*.
6. **Pains**: barriers, costs, risks. **Gains**: outcomes/wins they seek.
7. **Link to JTBD**: write one statement: `When <situation>, I want <motivation>, so I can <outcome>.` Derived from the map.
8. **Design implications**: convert the top 3 pains/gains into 3 actionable HMW questions or product bets.
9. **Mark gaps**: any quadrant with <2 evidence-backed entries is a research gap, not a finding.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Filling quadrants from team assumptions | Empathy theater, not empathy | Require participant ID per entry |
| Mixing segments in one map | Insights cancel out | One map per persona/JTBD |
| Treating Thinks/Feels as facts | Confuses inference with observation | Tag entries `OBS` vs `INF` |
| Generic emotions ("frustrated") | Not actionable | Name emotion + trigger |
| No JTBD or design implication | Pretty artifact, no decision impact | End with HMWs and owners |

## Output Format
- 6-zone canvas (Says/Thinks/Does/Feels + Pains/Gains) with WHO+GOAL header.
- Linked evidence (participant IDs, quote refs in repository).
- One JTBD statement and 3 HMW design implications.
- Open research questions for the next round.

## Authoritative References
- https://www.nngroup.com/articles/empathy-mapping/
- https://gamestorming.com/empathy-map/
- https://www.strategyzer.com/library/the-empathy-map
- https://indiyoung.com/thinking-styles-vs-personas/
- https://www.iso.org/standard/77520.html
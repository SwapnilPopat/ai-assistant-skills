---
name: user-persona
description: Create research-backed, behavior-led user personas with linked evidence, JTBD, and design implications. Use to make a segment actionable for a specific product decision — not as decorative documentation.
source: Alan Cooper, Indi Young, NN/g
---

# User Persona

Produce a behavioral persona grounded in evidence, scoped to a decision, with clear design implications and known gaps.

## When to Use
- Aligning a team on a primary user before scoping a feature or redesign.
- Distilling repository-wide research into a small set of decision-shaping archetypes.
- Pairing with a Job-to-Be-Done and journey map to drive product strategy.
- **When NOT to use**: as a substitute for primary research, for branding/marketing demographics, or to justify a pre-decided design.

## Stack Baseline (2026)
| Need | Tool / Standard |
|---|---|
| Repository | Dovetail, Condens — link every persona claim to tagged evidence |
| Survey for validation | Lyssna, Typeform, Qualtrics |
| Behavioral analytics | Amplitude, GA4, Mixpanel — segment by behavior, not bio |
| Canvas | FigJam, Miro |
| AI assistance | Use to draft narrative voice; never to invent attributes — cite source per field |
| Method | Cooper *About Face*, Indi Young *Practical Empathy*, NN/g personas |
| Compliance | GDPR pseudonymization; never use real participant names/photos |

## Prerequisites
- Minimum 6-12 interviews per segment, ideally triangulated with analytics or survey data.
- A stated decision the persona must serve ("who is the redesign of the trader cockpit primarily for?").
- Decision on persona type: **proto-persona** (assumption-based, hypothesis only) or **validated persona** (research-grounded).

## Instructions
1. **Cluster by behavior**: from research, group participants by recurring behaviors, mental models, and workflows — not age/job title.
2. **Define 2-4 personas** max; more dilutes the design target. Pick a clear **primary** — the one the design must satisfy first; others are secondary or anti-personas.
3. **For each persona, specify**:
   - **Name + 1-line mindset quote** (from real research, attributed to a participant cluster).
   - **Behavioral variables**: novice↔expert axes that matter for this product (e.g. risk tolerance, automation preference).
   - **Goals**: end goals (functional), experience goals (emotional), life goals (social) — Cooper's three layers.
   - **JTBD**: `When <situation>, I want <motivation>, so I can <outcome>.`
   - **Frustrations & workarounds**: linked to evidence IDs.
   - **Context**: tools, environment, constraints, channels.
   - **Anti-goals**: what they explicitly don't want or won't tolerate.
   - **Design implications**: 3-5 HMW-style implications for the current decision.
   - **Evidence base**: count of interviews, survey n, analytics signals; confidence H/M/L.
4. **Mark gaps**: missing data, single-source claims, segments under-represented.
5. **Validate**: re-test core attributes via survey or behavioral data when claims drive significant investment.
6. **Version it**: personas evolve — date, version, owner, last-evidence-refresh.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Stock photo + cute name + zero evidence | "Empathy theater"; teams disengage | Cite evidence per field; show confidence |
| Demographics-led ("45-year-old mom of two") | Behavior, not bio, predicts use | Lead with behavioral variables |
| 8 personas to please everyone | No design target | Cap at 2-4; name a primary |
| Static, never updated | Becomes a museum piece | Quarterly refresh, owner accountable |
| Treating proto-personas as validated | Bets on assumption | Tag clearly; plan validation |
| Persona without JTBD or design implication | Decoration, not decision | Always tie to a job and HMWs |

## Output Format
- Persona card per archetype with the fields above on one page.
- Behavioral-variable matrix (axes × personas) showing differentiation.
- Primary persona designation with rationale.
- Evidence appendix linking every claim to repository tags or survey items.
- Open research questions and validation plan.

## Authoritative References
- https://www.nngroup.com/articles/persona/
- https://www.nngroup.com/articles/persona-creation/
- https://indiyoung.com/thinking-styles-vs-personas/
- https://www.cooper.com/journal/2008/05/the_origin_of_personas
- https://www.iso.org/standard/77520.html
- https://gdpr.eu/

---
name: summarize-interview
description: Convert an interview transcript into a structured, evidence-linked summary with tags, quotes, and design implications. Use after each session to feed the research repository without losing nuance to AI summarization.
source: NN/g, ResearchOps Community, Indi Young
---

# Summarize Interview

Produce a per-session summary that survives synthesis: tagged, quote-anchored, and traceable.

## When to Use
- Right after each interview (within 24h while memory is fresh).
- Standardizing inputs into Dovetail/Condens for cross-session affinity work.
- Sharing rapid readouts with stakeholders without compromising rigor.
- **When NOT to use**: as the *only* artifact — a summary is not synthesis. Always pair with cross-session analysis.

## Stack Baseline (2026)
| Need | Tool / Standard |
|---|---|
| Transcript | Otter.ai, Whisper, Lookback auto-transcript |
| Repository + tagging | Dovetail, Condens |
| AI summarization | Dovetail Magic, Notion AI, ChatGPT — draft only; verify every quote against transcript timestamps; AI fabricates plausible-sounding quotes |
| Method | NN/g thematic analysis, Indi Young listening sessions |
| Compliance | GDPR — strip PII before sending transcripts to third-party AI; honor consent scope |

## Prerequisites
- Verbatim transcript with timestamps and a participant ID.
- A defined tagging taxonomy (or accept that ad-hoc tags will need rework).
- The original research questions and interview guide for context.

## Instructions
1. **Read fully once** before summarizing — no skim-summarize loop.
2. **Capture metadata**: participant ID, segment, role, date, duration, moderator, consent scope.
3. **Apply the tagging taxonomy**: combine top-down a priori codes (your research questions) with bottom-up emergent codes. Limit to 8-15 active codes per project; merge duplicates weekly.
4. **Extract quotes**: 5-10 verbatim, each with timestamp + topic tag. Mark whether it's `OBS` (observation) or `INF` (inference).
5. **Identify behavior episodes**: concrete past-tense stories — these are gold for JTBD and journey work.
6. **Note pains, workarounds, delighters** with severity (H/M/L) and frequency hint.
7. **Surprises & disconfirmers**: anything that contradicts assumptions or other participants — flag explicitly.
8. **Open questions**: what you could not answer; route to next session or other method.
9. **Confidence per insight**: explicit (stated) vs inferred; single source vs corroborated.
10. **Sanity-check AI output**: if used, spot-check 100% of quotes for hallucination; reject any quote you can't pinpoint in the transcript.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| AI-summarized quotes shipped unchecked | Fabrications enter the repository | Verify each quote against timestamp |
| Free-form tags | Synthesis becomes archaeology | Maintain a shared, pruned taxonomy |
| Summary = transcript paraphrase | Adds no signal | Force pains/JTBD/quotes structure |
| Mixing observation with inference | Hardens guesses into facts | Tag `OBS` vs `INF` |
| Skipping confidence | All findings look equal | Mark explicit vs inferred + corroboration |
| Stripping participant ID | Breaks evidence trail | Always preserve pseudonymized ID |

## Output Format
- Header: participant ID, segment, date, duration, moderator, consent scope.
- Profile (3-5 lines): role, context, relevant experience.
- Themes (3-5) with linked tags and verbatim quotes (with timestamps).
- JTBD candidates, pains (severity), workarounds, delighters, surprises.
- Open questions and recommended follow-ups.
- Confidence column per insight.

## Authoritative References
- https://www.nngroup.com/articles/thematic-analysis/
- https://dovetail.com/research/how-to-analyze-qualitative-data/
- https://condens.io/learn/
- https://indiyoung.com/listening-deeply/
- https://researchops.community/
- https://gdpr.eu/

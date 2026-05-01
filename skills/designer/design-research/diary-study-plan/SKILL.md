---
name: diary-study-plan
description: Plan a longitudinal diary or experience-sampling study with prompts, cadence, capture media, and analysis framework. Use to understand in-context behavior, emotion, and decisions over days or weeks.
source: NN/g, ResearchOps Community, Indi Young
---

# Diary Study Plan

Design a longitudinal study that captures user behavior in real context, over time, at the moment it happens.

## When to Use
- Behavior unfolds over days/weeks (onboarding, habit formation, chronic workflows).
- You need ecological validity that lab/usability tests cannot give.
- Triangulating with analytics to add the *why* behind observed patterns.
- **When NOT to use**: time-pressed decisions (use interviews), one-shot task evaluation (use usability test), or when ESM frequency would burn participants out for low signal.

## Stack Baseline (2026)
| Need | Tool / Standard |
|---|---|
| Diary platform | Indeemo, dscout, Ethnio Diary, Lookback Self-Capture |
| Prompts / ESM | Native push, SMS, email triggers; in-app deep links |
| Repository + tagging | Dovetail, Condens |
| Transcription | Otter.ai, Whisper (audio/video entries) |
| AI synthesis | Dovetail Magic — verify against raw entries; never aggregate quotes blindly |
| Method | NN/g diary study guides; Indi Young listening sessions for follow-ups |
| Compliance | GDPR explicit consent for media + on-device data; participant right to withdraw and delete |

## Prerequisites
- A research question that genuinely requires time/context (challenge it first).
- Recruiting pipeline able to deliver compliant participants and a backup pool (~30% over-recruit for attrition).
- Incentives sized for effort: typical 2-week study ≈ $150-300 USD equivalent.

## Instructions
1. **State the goal as a temporal question**: e.g. *"How does trust in the AI assistant evolve over the first two weeks of use, and what events shift it?"*
2. **Pick the design**: free-form daily, event-contingent (only when X happens), signal-contingent (ESM pings 3-5×/day), or hybrid. Match cadence to event frequency.
3. **Recruit**: 8-15 completers per segment; over-recruit 30%. Screen for tech comfort with the capture tool.
4. **Onboard**: live or recorded kickoff; require 1 practice entry before day 1; share a written participant guide and consent.
5. **Author prompts**: 1 structured (rating, tag) + 1 open-ended per entry; rotate phrasing to fight prompt fatigue. Cap to ≤2 minutes per entry.
6. **Define capture media**: photo/video/voice/text — pick the lightest that answers the question. Audio + auto-transcript is often the sweet spot.
7. **Mid-point check-in**: 15-min interview around day 5-7 to deepen interesting entries and re-engage drifters.
8. **Closeout interview**: 30-45 min retrospective per participant; review their own entries together (cued retrospection).
9. **Analysis**: tag entries by participant × day × theme; build per-participant journeys, then cross-cut for patterns.
10. **Operate compliantly**: log consent, retention period, deletion SLA; redact PII in third-party transcripts.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Daily prompts on rare events | Empty entries, attrition | Use event-contingent triggers |
| Long prompts | Drop-off after day 3 | ≤2 min, rotating wording |
| No mid-study touchpoint | Silent attrition, shallow entries | Day-5 check-in + nudges |
| Treating entries as transcripts | Loses the moment-in-time signal | Tag with timestamp + emotion at capture |
| Auto-summarizing with AI without source check | Confabulated themes ship as findings | Spot-check 20% per participant |
| Skipping closeout interview | No "why" behind the entries | Always do cued retrospection |

## Output Format
- Plan doc: goal, design, sample, prompts schedule, incentives, consent, analysis approach, timeline.
- Participant guide (≤2 pages) and onboarding script.
- Tagging codebook seeded with a priori themes + space for emergent ones.
- Risk register (attrition, data quality, ethical) with mitigations.

## Authoritative References
- https://www.nngroup.com/articles/diary-studies/
- https://www.indeemo.com/blog/diary-study
- https://researchops.community/resources
- https://indiyoung.com/listening-deeply/
- https://gdpr.eu/
- https://www.iso.org/standard/77520.html

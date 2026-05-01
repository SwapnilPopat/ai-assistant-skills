---
name: presentation-deck
description: Build executive-ready design decks — storyline first (Pyramid/SCQA), one-slide summary, accessible visuals — that drive a decision rather than show work.
---

# Presentation Deck

A deck framework that puts the recommendation first and earns the rest of the audience's attention with evidence.

## When to Use

- Executive review where a decision is required
- Pitching a design strategy or system investment
- Quarterly business review for the design org
- All-hands or town-hall design showcase
- External: conference talk or client pitch
- Async distribution where the deck must stand alone

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Narrative | Minto Pyramid Principle or SCQA |
| Authoring | Figma Slides, Pitch, Google Slides, Keynote |
| Diagrams | FigJam / Miro exports, Mermaid for flows |
| Data viz | Datawrapper, Observable, native chart libs |
| Accessibility | Alt text, contrast (APCA), no color-only meaning |
| Delivery | Loom for async, in-person + recorded for sync |
| Reuse | Master template with brand tokens; component slides |

## Prerequisites

- One-sentence recommendation written before any slide
- Audience analysis: who decides, what they care about, what they already know
- Evidence available (research, data, benchmarks, prototypes)
- Time budget agreed (5 / 15 / 45 min) — drives slide count
- Reviewer scheduled for a dry run

## Instructions

1. **Storyline before slides.** Outline on one page using Pyramid:
   - **Governing thought** (the recommendation)
   - 3 supporting arguments
   - Evidence under each
   - Counter-arguments addressed
   Or SCQA for tension-driven exec audiences:
   - **Situation** → **Complication** → **Question** → **Answer**
2. **Open with the answer.** Slide 1 = one-slide executive summary: recommendation + 3 reasons + the ask. If they read nothing else, this is enough.
3. **Deck outline (15-min review).**
   - **1. Executive summary** (recommendation + ask)
   - **2. Why now** (situation + complication)
   - **3. What we learned** (evidence: research, data, benchmarks)
   - **4. Options considered** (1 slide, table form)
   - **5. Recommendation** (detail + scope + cost)
   - **6. Risks + mitigations** (table)
   - **7. Decision asked** (explicit Y/N or A/B)
   - **8. Appendix** (deep dives, methodology, more screens)
4. **One idea per slide.** If the title is "Findings and recommendation", split. Title = the takeaway sentence, not the topic.
5. **Make data legible.** No 3D charts, no rainbow palettes, no chartjunk. Highlight the one data point that matters; everything else is grey. Cite source + window.
6. **Accessibility is non-negotiable.**
   - Alt text on every meaningful image
   - Contrast: text APCA Lc ≥ 60 on slide background
   - Never encode meaning in color alone (add label / shape / pattern)
   - Captions on any embedded video
   - Speaker notes contain the spoken narrative for screen readers
7. **Rehearse to time.** A 15-min deck is rehearsed in 12. Cut, don't speed-read.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Recommendation in the appendix | Audience misses the point | Slide 1 is the answer |
| Process slides ("our journey") | Eats time execs don't have | Move to appendix |
| Title says topic, not takeaway | Reader has to infer | Title = a sentence |
| Walls of bullets | Nobody reads | One idea, one visual |
| Color-only meaning | Inaccessible, fails on projector | Add label/shape; check APCA |
| No explicit ask | Meeting ends with no decision | Final slide is the decision asked |

## Output Format

- 8–12 slide deck (15-min review) + appendix
- One-slide executive summary exportable as PNG/PDF
- Speaker notes for every slide (also serves accessibility)
- Async version: Loom (≤8 min) walking the deck
- Source data and prototypes linked in the appendix

## Authoritative References

- https://www.barbaraminto.com/
- https://www.mckinsey.com/featured-insights/leadership/the-pyramid-principle
- https://www.edwardtufte.com/tufte/books_vdqi
- https://www.w3.org/WAI/teach-advocate/accessible-presentations/
- https://blog.datawrapper.de/

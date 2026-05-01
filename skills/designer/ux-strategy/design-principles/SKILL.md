---
name: design-principles
description: Craft 4-7 prescriptive, trade-off-aware design principles in the form "We always X even if Y" so teams can resolve real decisions, not recite platitudes.
---
# Design Principles
Principles earn their keep when they *cut options*. If a principle could not lose a fight, delete it.

## When to Use
- Establishing a new product, brand, or design system.
- Recurring debates that re-litigate the same trade-off.
- Design reviews lacking a shared rubric.
- Onboarding new designers, PMs, or agencies.
- Aligning multi-team or platform work to one voice.
- After a strategy or audience pivot.

## Stack Baseline (2026)
| Layer | Tool / Framework |
|---|---|
| Strategy input | North Star vision, JTBD, brand pillars |
| Trade-off framing | Strategyzer Value Proposition Canvas |
| Pattern lineage | Spotify, GOV.UK, Atlassian, Apple HIG, Material 3 |
| Validation | Heuristic review, design crit rubric |
| Workshop | Miro / FigJam dot-vote, affinity |
| Publishing | Design system docs (Zeroheight, Storybook MDX, Notion) |

## Prerequisites
- Clear product strategy and target audience.
- A backlog of past design decisions and their tensions (mine review notes, ADRs).
- Cross-functional working group (design, PM, eng, content, research).
- Authority to ratify and publish.

## Instructions
1. **Mine tensions.** List 15-25 real trade-offs the team has fought over (speed vs control, density vs clarity, automation vs transparency). Principles must answer at least one tension each.
2. **Draft in the canonical form.** `We always ___ even if ___`. The "even if" clause names the cost we accept. If the cost is empty, the principle is a platitude.
3. **Limit to 4-7 principles.** More cannot be remembered; fewer cannot cover the surface. Rank-order so conflicts resolve top-down.
4. **Pressure-test each principle** with three real past decisions. It must (a) be invokable, (b) change the answer in at least one case, (c) be falsifiable by example.
5. **Add do/don't exemplars** — one screenshot or pattern per principle, plus a sibling anti-example.
6. **Define the test.** For each principle, write the question a reviewer asks in crit ("Does this honor *X even if Y*?").
7. **Publish & socialize.** Add to design system, crit template, and PR/design-review checklist. Train via 2-3 worked examples.
8. **Review cadence.** Re-examine annually or after a strategy shift; retire principles that no longer cut decisions.

### Format
```
P1. We always <action / stance>, even if <accepted cost>.
   Why: <link to strategy/JTBD>
   Test: <reviewer question>
   Do: <example>     Don't: <anti-example>
```

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
|---|---|---|
| Empty platitudes ("Be delightful") | Wins no argument; everyone agrees | Force the "even if" clause; reject without it |
| Too many principles (10+) | Nobody recalls; all get ignored | Cap at 7; merge or retire |
| Universally true ("Be user-centered") | Could appear in any company's deck | Make it distinctive to *this* product/audience |
| No prioritization | Conflicting principles paralyze | Rank-order; document tie-break |
| Authored in isolation | No adoption | Co-create with eng/PM/content; ratify publicly |
| Never invoked in crit | Becomes wallpaper | Bake into review checklist and PR template |

## Output Format
- `design-principles.md` with 4-7 principles in canonical form.
- One do/don't pair per principle (image or pattern link).
- Inclusion in design system docs and crit/PR review templates.
- Changelog with date, rationale, and decision-maker.

## Authoritative References
- GOV.UK — Design Principles: https://www.gov.uk/guidance/government-design-principles
- Spotify Design: https://spotify.design/
- Julie Zhuo — The Year of the Looking Glass: https://medium.com/the-year-of-the-looking-glass
- Jared Spool — UIE articles on design principles: https://articles.uie.com/
- Apple Human Interface Guidelines — Themes & Principles: https://developer.apple.com/design/human-interface-guidelines/

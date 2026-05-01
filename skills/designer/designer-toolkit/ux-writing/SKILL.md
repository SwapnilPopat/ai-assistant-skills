---
name: ux-writing
description: Write product copy with a constant voice and contextual tone — error / empty / onboarding / button patterns, plain language (Flesch), inclusivity, localization, and AI-drafting boundaries.
---

# UX Writing

A practitioner's guide to interface copy that is clear, kind, inclusive, localizable, and on-brand.

## When to Use

- Designing flows where copy is the interaction (onboarding, errors, empty states)
- Establishing or refreshing a voice + tone system
- Reviewing AI-generated drafts before they ship
- Localization or RTL rollout requires copy discipline
- Auditing existing product for inconsistency or harm
- Writing microcopy for buttons, labels, tooltips, notifications

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Voice & tone | Voice constants + tone matrix per context |
| Plain language | Hemingway / Flesch–Kincaid Grade 6–8 target |
| Inclusivity | Conscious-language guides (Google, MS, GOV.UK) |
| Strings management | i18n keys via Lokalise / Crowdin / Phrase |
| Pseudo-localization | +30 % length test; RTL mirror |
| AI assist | LLM drafts with style guide context; human edits ship |
| Review | Content reviewer on every PR via CODEOWNERS |

## Prerequisites

- Brand voice defined (3–5 adjectives + do/don't examples)
- Style guide published (capitalization, punctuation, numerals, dates, units)
- i18n pipeline in place; no hardcoded English in components
- Content reviewer role / RACI exists
- Inclusive-language list adopted (replace harmful or exclusionary terms)

## Instructions

1. **Voice (constant) vs Tone (variable). Voice & tone matrix:**

   | Context | Tone | Notes |
   | --- | --- | --- |
   | Onboarding | Warm, encouraging | Use "you"; celebrate small wins |
   | Empty state | Helpful, opportunity-framed | Suggest the next action |
   | Error (user mistake) | Calm, instructive, no blame | Say what to do, not what went wrong |
   | Error (system fault) | Honest, accountable | Apologize once; offer recovery |
   | Destructive confirm | Direct, specific | Name the consequence; verb the button |
   | Success | Brief, factual | No exclamation overuse |
   | Notification | Scoped, time-aware | Reason + action; mute path visible |

2. **Microcopy patterns.**
   - **Buttons:** verb + object (`Save changes`, not `OK`); never `Submit` or `Click here`.
   - **Labels:** sentence case; no colons; no asterisk-only required (use word "required").
   - **Errors:** *what + why + how to fix*. "Email is required" → "Add an email address so we can confirm your account."
   - **Empty states:** *what this is + why it's empty + a primary action*.
   - **Onboarding:** progress visible; skip path always available; copy ≤ 12 words per step.
   - **Destructive confirm:** "Delete 14 projects? This can't be undone." Buttons: `Delete` / `Cancel`.
3. **Plain language.** Target Flesch–Kincaid grade 6–8. Prefer common words (`use` over `utilize`), short sentences (≤20 words), active voice, second person.
4. **Inclusive & accessible.**
   - Avoid metaphors that don't translate (sports, war, body, mental-health idioms)
   - Replace harmful terms (`whitelist/blacklist` → `allowlist/blocklist`; `master/slave` → `primary/replica`)
   - Gender-neutral by default (`they`, role-based)
   - Don't rely on color or icon alone to convey meaning
   - Match heading hierarchy semantically
5. **Localization-ready.**
   - One sentence per i18n key; no concatenation
   - ICU MessageFormat for plurals + gender + numbers
   - Pseudo-locale test (+30 % length, accents, RTL) before merge
   - Keep variables labeled (`{userName}` not `{0}`)
6. **AI-assisted drafting boundaries.**
   - LLM may draft *first versions* with the style guide pasted as system prompt
   - A human content reviewer must edit and approve before merge
   - Never send PII to a third-party LLM; use approved tooling
   - Log prompts + outputs for sensitive surfaces (legal, medical, finance)

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Voice = tone (always perky) | Tone-deaf in errors / destructive flows | Matrix per context |
| Cute over clear | Confuses; fails localization | Plain language; idioms last |
| `OK` / `Submit` buttons | Ambiguous; bad for screen readers | Verb + object |
| Hardcoded strings | Blocks i18n | All copy via i18n keys |
| Concatenated sentences | Breaks word order in many locales | One key, one sentence; ICU |
| Shipping LLM output unedited | Hallucinated facts, off-brand voice | Human review gate enforced |

## Output Format

- Voice & tone matrix in the style guide (Notion / repo `docs/voice.md`)
- Pattern library: button / label / error / empty / onboarding / destructive
- i18n keys with comments for translators (context, max length)
- Pseudo-locale screenshots in PR
- Content review checkbox in PR template

## Authoritative References

- https://developers.google.com/style
- https://design.gov.uk/design-system/styles/voice-and-tone/
- https://learn.microsoft.com/style-guide/welcome/
- https://www.shopify.com/polaris/content
- https://material.io/design/communication/writing.html
- https://unicode-org.github.io/icu/userguide/format_parse/messages/

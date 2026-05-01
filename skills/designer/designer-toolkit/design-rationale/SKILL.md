---
name: design-rationale
description: Capture design decisions as ADR-style records — Status, Context, Decision, Alternatives, Consequences — linked to research evidence so the team stops relitigating choices.
---

# Design Rationale

A lightweight, version-controlled record that explains *why* a design choice was made, not just what shipped.

## When to Use

- A decision sets a precedent or affects multiple squads
- Research, accessibility, brand, or legal constraints shape the outcome
- A previous decision is being reversed or amended
- Onboarding new team members who ask "why is it like this?"
- Senior review or audit needs traceability
- A trade-off was significant (perf vs richness, accessibility vs density, etc.)

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Format | ADR (Architecture Decision Record) adapted for design |
| Storage | Repo `docs/adr/NNNN-kebab-title.md` (preferred) or Notion DB |
| Numbering | Zero-padded `0001`, never reused, never reordered |
| Linking | Two-way links to Figma frame, Linear ticket, research evidence |
| Diffing | Git via Conventional Commits (`docs(adr): ...`) |
| Review | CODEOWNERS includes design lead on `/docs/adr/` |
| Index | `docs/adr/README.md` table sorted by status |

## Prerequisites

- ADR template adopted and published in the repo / Notion
- Numbering convention agreed; first ADR is `0001-record-architecture-decisions`
- Research repo (Dovetail / Notion) with stable URLs
- Status lifecycle defined: `Proposed` → `Accepted` → `Deprecated` / `Superseded by NNNN`
- Designers trained: ADR is the *single* place for the decision

## Instructions

1. **Use this template (one file):**

   ```markdown
   # NNNN: <Decision title in present tense>

   - Status: Proposed | Accepted | Deprecated | Superseded by NNNN
   - Date: YYYY-MM-DD
   - Deciders: @design-lead, @pm, @eng-owner
   - Tags: tokens, navigation, accessibility, ...

   ## Context
   What forces are at play (user need, research evidence, constraints, prior art)?

   ## Decision
   What we will do, in active voice. One sentence preferred.

   ## Alternatives Considered
   - Option A — pros / cons / why rejected
   - Option B — pros / cons / why rejected

   ## Consequences
   Positive, negative, and follow-ups (tickets, deprecations, codemods).

   ## Evidence
   - Research: <link to Dovetail clip / report>
   - Prototype / Figma: <link>
   - Related ADRs: 0007, 0012
   ```

2. **Write in the moment, not after.** ADRs lose value if backfilled. Author within 1 business day of the decision.
3. **One decision per ADR.** Bundling hides trade-offs. Split if you find yourself using "and also".
4. **Cite evidence, not opinion.** Link the research clip, the analytics query, the WCAG section, the brand guideline. "Stakeholder preference" is a valid context, but name it explicitly.
5. **Show the alternatives honestly.** At least two; describe what you said *no* to and why. This is the part future readers need most.
6. **Status transitions are commits.** `Accepted → Deprecated` is a PR with a new commit; never silently edit. Superseding ADRs cross-link both ways.
7. **Maintain the index.** `docs/adr/README.md` lists ID / title / status / date. Generated from front-matter is fine.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Backfilled ADRs | Rationalize, not reason | Author within 1 day or skip honestly |
| Multi-decision documents | Trade-offs become invisible | One ADR per decision |
| No alternatives section | Reads as fait accompli | Require ≥2 alternatives or mark "none" with reason |
| Opinion as evidence | Decision can't survive scrutiny | Link research / data / standard |
| Edited in place after acceptance | Loses audit trail | Supersede with new ADR |
| ADRs in private docs only | Engineering can't find them | Repo-first; mirror to Notion if needed |

## Output Format

- Markdown ADR file in `docs/adr/`, kebab-cased title
- Linked from the Linear ticket and the Figma frame description
- Index entry in `docs/adr/README.md`
- Conventional Commit on creation and status changes
- Optional 2-min Loom recap pinned in Slack thread

## Authoritative References

- https://adr.github.io/
- https://github.com/joelparkerhenderson/architecture-decision-record
- https://cognitect.com/blog/2011/11/15/documenting-architecture-decisions
- https://www.thoughtworks.com/radar/techniques/lightweight-architecture-decision-records
- https://www.nngroup.com/articles/design-rationale/

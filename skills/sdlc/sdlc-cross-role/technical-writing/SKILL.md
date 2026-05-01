---
name: technical-writing
description: Write clear technical docs that match the right type (tutorial, how-to, reference, explanation) per Diátaxis, with a structure, voice, and review process that actually gets read. Use when authoring READMEs, ADRs, runbooks, API docs, or design documents.
source: self
date_added: 2026-04-30
---

# Technical Writing

Write docs people use. Pick the right document type, lead with the reader's task, and keep it current.

## When to Use

- Writing or revising a README, getting-started guide, runbook, ADR, RFC, design doc, or API reference.
- Standing up a docs site or developer portal.
- Reviewing PR descriptions, release notes, or postmortems.

## Pick the Right Type (Diátaxis)

| Type | Reader's question | Example |
| --- | --- | --- |
| **Tutorial** | "Teach me by doing" | First-run walkthrough, end-to-end example |
| **How-to** | "How do I accomplish X?" | "Configure SSO with Okta", "Roll back a deploy" |
| **Reference** | "What exactly does this do?" | API reference, CLI flags, config schema |
| **Explanation** | "Why does this work this way?" | Architecture overview, ADR, design rationale |

Don't mix types in one document. Tutorials confuse if they reference unwritten reference; explanations bore if they include 14 steps.

## Universal Rules

1. **Lead with the task.** Title and first sentence say what the reader will accomplish.
2. **Front-load conclusions.** Summary, then detail. Pyramid, not mystery novel.
3. **Active voice, second person.** "Run `npm install`" — not "the dependencies should be installed".
4. **Concrete > abstract.** Real commands, real output, real file paths. Avoid "simply", "just", "easily".
5. **Short sentences and paragraphs.** Aim for one idea per paragraph; under ~25 words per sentence.
6. **Scannable.** Headings, lists, tables, code blocks. Most readers skim before they read.
7. **One source of truth.** Link, don't copy. Duplicated docs go stale at different rates.
8. **Show, then tell.** Code example first; explanation after.
9. **State the audience and prerequisites** at the top of any guide.
10. **Date or version stamp** anything that ages (compatibility, screenshots, pricing).

## Structure Templates

### README

1. One-sentence elevator description (what it is, who it's for).
2. Status badges (build, version, license).
3. Quick start (3 commands max to a working state).
4. Key concepts (3-5 bullets).
5. Links: full docs, contributing, license, security.
6. Avoid putting reference material in the README — link out.

### ADR (Architecture Decision Record)

```
# ADR-NNN: Title (verb phrase)
Status: Proposed | Accepted | Superseded by ADR-XXX
Date: YYYY-MM-DD
Context: Why are we deciding now? Constraints?
Decision: What did we choose?
Consequences: Positive, negative, follow-ups.
Alternatives Considered: One paragraph each, why rejected.
```

Keep ADRs short (<2 pages), immutable once accepted (supersede with a new ADR).

### Runbook

1. **When to use** — exact alert/symptom that triggers it.
2. **Severity & owner**.
3. **Diagnose** — what to check, in order, with copy-paste commands.
4. **Mitigate** — short-term fixes (rollback, scale, failover), reversible.
5. **Recover** — return to normal.
6. **Escalate** — who and when.
7. **Postmortem trigger** — when to open one.

### API Reference (per endpoint)

- HTTP method + path
- Auth required, scopes
- Path/query/body parameters with types, constraints, examples
- Response: status codes, body schema, examples (success + error)
- Idempotency, rate limits, pagination semantics
- Changelog notes

### Design Doc / RFC

- Problem & non-goals
- Proposed solution + alternatives
- API or data model changes
- Risks, security, privacy, observability
- Rollout, backwards compatibility, migration
- Open questions

## Voice & Style

- Inclusive language; avoid idioms that don't translate.
- Define acronyms on first use per page.
- Prefer the project's terminology consistently — keep a small glossary.
- Don't apologize, don't market ("blazingly fast", "simply"). Show evidence or remove.
- Past-tense in postmortems and ADRs; present-tense in reference; imperative in how-tos.

## Code & Commands

- Always specify the language for code fences.
- Show inputs and expected outputs for commands.
- Use placeholders that look like placeholders: `<your-project-id>`, not `myproject123`.
- Don't paste secrets, real names, real domains.
- Keep examples runnable end-to-end; test them in CI when possible (`mdsh`, `doctest`, `pytest --doctest-modules`).

## Diagrams

- Mermaid or PlantUML in source for diff-able diagrams.
- One diagram per concept; label arrows; show direction of data flow.
- Don't substitute a diagram for the explanation; pair them.
- For architecture, prefer the **C4 model** (Context, Container, Component, Code) — keep to the level the audience needs.

## Tooling Baseline

- Docs in the repo close to code; rendered via Docusaurus, MkDocs, Astro Starlight, or VitePress.
- Markdown lint (`markdownlint`), spelling (`cspell`), link checker (`lychee`) in CI.
- PR template prompts for "docs updated?".
- Search built in (Algolia DocSearch, Pagefind).
- Version the docs alongside the software when behavior changes between versions.

## Anti-Patterns

- "Coming soon" pages that stay for years.
- Screenshots used where text + a code block would do (screenshots break on every UI tweak).
- README that's a wall of text with no quick start.
- ADRs written after the fact to look compliant; or ADRs nobody reads because they're 30 pages.
- Runbooks written once, never updated, full of stale URLs.
- Auto-generated reference docs treated as the only docs (no how-tos).
- "We'll document it later" — almost never happens.

## Review Checklist

- Right Diátaxis type for the reader's need?
- Title states the outcome.
- Prerequisites and audience explicit.
- Examples runnable; commands and outputs match latest version.
- No duplication; links in place.
- Style: active voice, second person, scannable.
- Markdown lint + link check pass.
- Owner listed; review/expiry date if applicable.

## References

- Diátaxis framework — https://diataxis.fr/
- Google developer documentation style guide
- Microsoft Writing Style Guide
- Write the Docs community: https://www.writethedocs.org/
- "Docs for Developers" (Bhatti, Corleissen, et al.)

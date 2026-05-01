---
name: pattern-library
description: Run a pattern library distinct from the component library — with proposal → spike → adopt → deprecate governance, anti-pattern catalog, and codemod-backed migration policy.
source: https://www.w3.org/WAI/ARIA/apg/
---
# Pattern Library
Patterns are reusable *solutions to recurring UX problems*; components are their concrete implementations. This skill runs the pattern library as a governed knowledge base, not a wiki dumping ground.

## When to Use
- A new problem keeps appearing across products and a shared solution is needed.
- Multiple components implement the same UX problem inconsistently and need consolidation.
- A pattern must be deprecated and replaced (e.g., dropdown nav → command palette).
- An AI agent needs a pattern catalog to constrain its UI suggestions.
- Establishing governance to stop ad-hoc UX divergence.

## Stack Baseline (2026)
| Concern | Tool / Standard |
| --- | --- |
| Semantic foundation | ARIA Authoring Practices Guide 1.3 (each pattern maps to an APG widget where applicable) |
| Source of truth | Markdown / MDX in same repo as the design system; PR-based governance |
| Status taxonomy | Proposed → Spiking → Adopted → Stable → Deprecated → Archived |
| Migration | Codemods (`jscodeshift`, `ts-morph`) shipped alongside deprecation |
| Research backing | Research repo links (Dovetail, Notion) attached to each pattern |
| Visual examples | Storybook stories demonstrating good vs anti-pattern |
| Catalogs to learn from | Nielsen Norman patterns, Material 3, Apple HIG, GOV.UK Design System |

## Prerequisites
- A repo / docs site with a `patterns/` section and Diátaxis IA in place.
- A council / DRI list responsible for adoption decisions.
- Naming convention and component spec workflows already defined.

## Instructions
1. **Distinguish pattern from component.** A pattern is *problem + solution shape* (e.g., “destructive confirmation”); a component is the implementation (`ConfirmDialog`). One pattern may have multiple components across platforms.
2. **Pattern entry skeleton:**
   ```md
   # Destructive Confirmation
   Status: Adopted • Since: 2025-09 • Owner: @ds-council
   ## Problem
   Users perform irreversible actions; we must prevent accidental loss without nagging.
   ## Context
   When the action cannot be undone within the session and affects shared data.
   ## Solution
   Two-step confirmation with explicit verb match for high-blast-radius actions; single-step modal for medium.
   ## Anatomy
   ## Variants
   - High blast radius: typed-confirmation modal
   - Medium: confirm modal with destructive button
   - Low: inline undo toast (10s)
   ## Behavior
   ## Accessibility (APG: alertdialog)
   ## Examples — Do / Don't
   ## Implementations
   - Web: `ConfirmDialog`, `UndoToast`
   - iOS: `UIAlertController` destructive style
   ## Research backing
   ## Related patterns
   ## Changelog
   ```
3. **Governance lifecycle.**
   - **Proposal** — issue using a pattern proposal template (problem, evidence, alternatives).
   - **Spike** — time-boxed prototype, optional research.
   - **Adopt** — council vote; status set to Adopted; component(s) implement it.
   - **Stable** — 1+ release in production with no breaking changes.
   - **Deprecate** — replacement linked, migration codemod shipped, ≥ 2 minor versions notice.
   - **Archive** — moved to `patterns/archive/` with reason.
4. **Anti-pattern catalog.** Every pattern lists prevalent anti-patterns with screenshots and *why* they fail (research, a11y, performance). Anti-patterns are first-class entries — they get linted (e.g., `eslint-plugin-org-ds` rule banning `confirm()` for destructive actions).
5. **Migration policy.** When deprecating a pattern, ship: (a) replacement docs, (b) codemod for the most common implementation, (c) deprecation warning in the component, (d) removal date.
6. **Cross-platform matrix.** Each pattern links to its web/iOS/Android implementation (or notes platform-only). Avoid web-only patterns leaking into native specs without review.
7. **Research traceability.** Every Adopted pattern links to ≥ 1 research artifact or external authority (NN/g, APG, GOV.UK).
8. **Knowledge graph.** Patterns link to: components that implement them, related patterns, parent patterns, and anti-patterns they replace. Render as a graph in docs.
9. **Quarterly audit.** Review Adopted patterns for usage telemetry; demote unused or contradicted patterns to Deprecated.

## Common Pitfalls
| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Treating patterns and components as synonyms | Bloats component library; obscures intent | Separate sections; pattern → component links |
| No governance | Library becomes contradictory grab-bag | Adopt the lifecycle in §3 with a council |
| Deprecation without migration | Consumers stuck on old patterns indefinitely | Ship codemod + warning + removal date |
| Patterns without research backing | Opinion-driven, hard to defend | Require ≥ 1 source on Adoption |
| Anti-patterns hidden in PR comments | Same mistakes recur | Publish as first-class entries with lint rules |
| Web-only patterns imposed on native | UX mismatch on iOS/Android | Cross-platform matrix gating |

## Output Format
Deliver a `patterns/` section containing: a pattern proposal template, a status-organized index, per-pattern MDX entries following the §2 skeleton, an anti-pattern catalog cross-linked from positive patterns, a deprecation log, and a knowledge-graph visualization. Include a `CONTRIBUTING.md` section for the lifecycle.

## Authoritative References
- ARIA APG — https://www.w3.org/WAI/ARIA/apg/
- Nielsen Norman Group patterns — https://www.nngroup.com/articles/
- GOV.UK Design System patterns — https://design-system.service.gov.uk/patterns/
- Material Design 3 patterns — https://m3.material.io/foundations
- Apple Human Interface Guidelines — https://developer.apple.com/design/human-interface-guidelines/
- jscodeshift (codemods) — https://github.com/facebook/jscodeshift

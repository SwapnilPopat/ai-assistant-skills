---
name: design-system-adoption
description: Drive design system adoption with measurable targets, contribution model, office hours, deprecation codemods, and Figma Library Analytics — treating the system as a product.
---

# Design System Adoption

A go-to-market plan for an internal design system, accountable to adoption metrics not just shipped components.

## When to Use

- New system launching or relaunching
- Adoption has plateaued; squads still ship one-off components
- Library Analytics show low usage or many detached instances
- Multiple brands / themes need to consume the same primitives
- Contribution backlog is growing but unowned
- Leadership asks "what is the system actually delivering?"

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Adoption telemetry | Figma Library Analytics + code-side component scanner |
| Distribution | Versioned npm package + Figma library, SemVer |
| Contribution | RFC + CODEOWNERS + Conventional Commits |
| Communication | `#ds-announcements`, monthly newsletter, changelog |
| Education | Storybook docs (Diátaxis), office hours, onboarding kit |
| Deprecation | Codemods (`npx @ds/codemods <name>`), 8-week minimum window |
| Governance | Council with squad reps; quarterly roadmap |

## Prerequisites

- System has a named owner / team with allocated capacity
- Tokens, primitives, and at least 10 production-ready components
- Code Connect mappings and Storybook stories for each component
- Adoption baseline measured (Figma Library Analytics + repo scan)
- Contribution model documented (RFC template, review SLA)

## Instructions

1. **Define the adoption metric** that matters to leadership. Examples:
   - **Coverage:** % of UI surface (by route or by component count) using system components
   - **Token compliance:** % of color / spacing / type values resolved via tokens (no raw hex)
   - **Detachment:** count of detached Figma instances, target trending down
   - **Time-to-first-component:** days from a new squad starting to first system import
2. **Adoption dashboard (publish weekly).**

   | Metric | Source | Target | Trend |
   | --- | --- | --- | --- |
   | Component coverage | Repo AST scan | 80 % critical paths | ↑ |
   | Token compliance | ESLint + stylelint | 95 % | ↑ |
   | Detached instances | Figma Library Analytics | -20 %/quarter | ↓ |
   | RFC throughput | Linear `ds-rfc` label | <14 d median | ↓ |
   | Office-hours attendance | Calendar | 5+ squads / month | flat |

3. **Contribution model.**
   - RFC template (problem, proposal, alternatives, API, a11y, migration)
   - Review SLA: triage in 2 days, decision in 10
   - Acceptance gates: Storybook story, a11y test, Chromatic baseline, docs page, changeset
   - CODEOWNERS routes PRs automatically
4. **Office hours.** Weekly 45 min, optional, posted agenda; outcomes summarized in `#ds-announcements`. Squads bring contributions, blockers, or migration questions.
5. **Onboarding kit.** A 30-minute path: install → import a Button → consume tokens → publish a release note. Pair with a champion in each squad.
6. **Deprecation with codemods.** Never deprecate without:
   - ADR (Context / Decision / Migration)
   - Codemod that does the rename / refactor
   - 1 minor release with warning, 1 minor with both available, removal in next MAJOR (≥8 weeks)
   - Announcement in `#ds-announcements` + changelog
7. **Treat the system as a product.** Roadmap, OKRs, customer (squad) interviews quarterly, NPS-style "would you recommend the system?" survey.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Components without adoption metrics | Can't prove value | Publish dashboard weekly |
| "Mandate" without enabling | Resentment, shadow systems | Onboarding kit + office hours first |
| Breaking changes without codemods | Squads stuck on old version | Codemod is part of acceptance |
| No champion per squad | System team becomes single point of failure | Identify + enable a champion |
| Contribution PRs sit | Contributors give up | Published SLA, escalate on breach |
| Library Analytics ignored | Drift goes unseen | Monthly review with action items |

## Output Format

- Adoption dashboard (Notion / Looker / Grafana) refreshed weekly
- RFC template + review SLA in repo
- Quarterly roadmap shared with PM + eng leadership
- Monthly changelog and newsletter
- Onboarding kit (Storybook docs page + Loom + checklist)

## Authoritative References

- https://www.designsystems.com/
- https://help.figma.com/hc/en-us/articles/360039238353-Library-analytics
- https://bradfrost.com/blog/post/the-design-system-ecosystem/
- https://medium.com/eightshapes-llc/measuring-impact-of-a-design-system-7f925af090f7
- https://storybook.js.org/docs/writing-docs
- https://diataxis.fr/

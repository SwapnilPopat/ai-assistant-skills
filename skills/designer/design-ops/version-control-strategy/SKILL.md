---
name: version-control-strategy
description: A version-control strategy for design — Figma Branching for files, SemVer + Conventional Commits + CODEOWNERS for the token / component repo, with a published deprecation policy.
---

# Version Control Strategy

How to version Figma files, design tokens, and component libraries so changes are traceable, reversible, and safe to consume.

## When to Use

- Multiple designers collaborate on a shared file or system
- A token or component change risks breaking downstream products
- You're migrating off Abstract (sunset) to Figma Branching
- The system has external consumers (other squads, white-label tenants)
- Audit / compliance requires change history and approvals
- A breaking change needs a controlled rollout with deprecation

## Stack Baseline (2026)

| Capability | Tool / Practice |
| --- | --- |
| Design file branching | Figma Branching (Abstract is sunset; do not adopt) |
| Library publish | Figma library with versioned release notes |
| Token / component repo | Git monorepo, SemVer, Conventional Commits |
| Code ownership | `CODEOWNERS` enforced on PR |
| Release | Changesets or semantic-release; published changelog |
| Visual review | Chromatic baseline approval gates PR |
| Docs | Diátaxis structure in Notion / Storybook docs |
| Tracking | Linear epic per major; ADRs for breaking changes |

## Prerequisites

- Figma Organization or Enterprise plan (Branching requires it)
- Token pipeline (Figma Variables → Style Dictionary → platform outputs)
- CI on the system repo running lint, tests, Chromatic, and changeset checks
- Naming convention enforced (frames, layers, components, tokens)
- Published deprecation policy (timeline, communication, codemod expectation)

## Instructions

1. **File / page / frame naming.**
   - File: `[Product] – [Surface] – [Status]`, e.g., `Checkout – Web – Production`
   - Page: `🚀 Production` `🛠 In Progress` `🔬 Explore` `🗄 Archive`
   - Frame: matches route / screen ID; states as variants, not duplicate frames
   - Components: `Group/Subgroup/Name` (e.g., `Form/Input/TextField`)
2. **Figma Branching workflow.**
   - `main` = Production page only; library publishes from main
   - Branch per ticket: `feat/login-redesign-LIN-1234`
   - Open a Figma branch review when ready; reviewers: design lead + system owner if components/tokens touched
   - Merge to main only after Chromatic + a11y + token-diff sign-off
3. **Library publish discipline.**
   - Publish only from main, with release notes linking the Linear ticket
   - Never publish a partially-migrated component; ship behind a new variant if needed
   - Library Analytics reviewed monthly: detached instances, low-adoption components flagged
4. **Token / component repo (Git).**
   - **SemVer:** MAJOR = breaking (renamed / removed / type change), MINOR = additive, PATCH = fixes
   - **Conventional Commits:** `feat(button): add tertiary intent`, `fix(token): correct elevation/2 alpha`, `feat!: rename color.brand` (`!` = breaking)
   - **CODEOWNERS:** `/tokens/* @ds-core` `/components/button/* @ds-button-owners`
   - **Changesets** on every PR; release pipeline auto-bumps + writes CHANGELOG
5. **Breaking change protocol.**
   - ADR required (Context / Decision / Alternatives / Consequences / Migration)
   - 1 minor release with deprecation warning + codemod (`npx @ds/codemods rename-brand`)
   - 1 minor release with both old + new available
   - Removal in next MAJOR, never sooner than 8 weeks; communicated in `#ds-announcements` and changelog
6. **Cross-link Figma ↔ code.** Every released component carries a Code Connect mapping and a Storybook story; release notes link both.

## Common Pitfalls

| Pitfall | Why it hurts | Fix |
| --- | --- | --- |
| Editing main file directly | No review, no rollback | Branching enforced; lock main |
| Silent breaking changes | Downstream products break in prod | SemVer + ADR + codemod required |
| Library publish from WIP | Half-built components ship | Publish only from main |
| Semantic drift between Figma and code | Tokens diverge, QA explodes | Style Dictionary diff in CI |
| No deprecation window | Teams scramble, trust erodes | 8-week minimum, codemod provided |
| Personal Figma files for shared work | Can't be branched or audited | Move to team / org space |

## Output Format

- `docs/versioning.md` — naming, branching, SemVer, deprecation policy
- `CODEOWNERS` and `.changeset/` configured in the system repo
- Figma branch review template + library release notes template
- ADRs for every breaking change in `docs/adr/`
- Public CHANGELOG and `#ds-announcements` posts

## Authoritative References

- https://www.figma.com/blog/introducing-branching/
- https://help.figma.com/hc/en-us/articles/360057620514-Guide-to-branching
- https://semver.org/
- https://www.conventionalcommits.org/
- https://github.com/changesets/changesets
- https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners

---
name: open-source-contribution
description: Contribute to and consume open source effectively — choosing projects, opening high-quality issues and PRs, managing licenses and CLAs, and operating an OSS project of your own. Use when sponsoring upstream work, releasing code externally, or evaluating an OSS dependency.
source: self
date_added: 2026-04-30
---

# Open Source Contribution

Be a good upstream citizen. Reciprocity is the price of leverage.

## When to Use

- Your team depends on an OSS project and needs a fix or feature.
- Considering open-sourcing internal code.
- Evaluating an OSS library before adoption.
- Setting OSS contribution policy at your company.
- Maintaining a project (yours or one you took over).

## Contributing to Existing Projects

### Before opening anything

1. Read `README`, `CONTRIBUTING`, `CODE_OF_CONDUCT`, recent issues, and the roadmap.
2. Search for an existing issue or PR — duplicates waste maintainer time.
3. For non-trivial changes, open an **issue first** to align on approach.
4. Respect the project's scope; don't push features the maintainer has already declined.

### Opening a great issue

- Title: short, specific (`Memory leak in WebSocket reconnect loop`, not `Bug`).
- Reproduction: minimum reproducible example, version, OS, runtime.
- Expected vs actual behavior with logs/stack traces in code blocks.
- What you tried; links to related issues.

### Opening a great PR

- One logical change per PR.
- Branch from latest `main`; keep up to date via rebase.
- Follow the project's code style and commit conventions.
- Tests for new behavior; tests updated for changed behavior.
- Update docs and changelog entry in the same PR.
- PR description: motivation, approach, alternatives considered, screenshots, and a checkbox list from `CONTRIBUTING`.
- Sign the CLA / DCO if required (`git commit -s` for DCO).
- Be patient — maintainers are volunteers; nudge politely after ~2 weeks.

### Code review etiquette

- Assume good faith; ask questions before asserting.
- Address every reviewer comment (fix, discuss, or push back with reasoning).
- Don't force-push during active review unless requested; use fixup commits, then squash at merge.

## License & Compliance

| License | Type | Notes |
| --- | --- | --- |
| MIT, BSD-2/3, Apache-2.0, ISC | Permissive | Safe for most commercial use; preserve notices |
| MPL-2.0 | Weak copyleft | File-level reciprocity |
| LGPL | Weak copyleft | Linking allowed; modifications must be released |
| GPL-2.0 / GPL-3.0 | Strong copyleft | Distribution triggers source release |
| AGPL-3.0 | Network copyleft | Triggers on SaaS use too — read carefully |
| SSPL, BUSL, Elastic License | Source-available, NOT OSI-approved | Treat as proprietary unless legal approves |

Operational rules:
- Maintain an SBOM and license inventory (Syft, FOSSA, ScanCode).
- Block disallowed licenses in CI.
- Preserve `LICENSE`, `NOTICE`, and copyright headers when redistributing.
- Get legal sign-off before adopting copyleft in a distributed product.

## Releasing Internal Code as OSS

Pre-release checklist:
- [ ] Strip secrets, internal hostnames, customer data from history (`git filter-repo`).
- [ ] Add `LICENSE` (Apache-2.0 is a common safe default), `README`, `CONTRIBUTING`, `CODE_OF_CONDUCT`, `SECURITY.md`.
- [ ] Add CI, test coverage badge, release automation (release-please, semantic-release).
- [ ] Sign releases (Sigstore/cosign) and tags (gpg/gitsign).
- [ ] Decide CLA vs DCO; document.
- [ ] Define governance: BDFL, steering committee, or foundation.
- [ ] Set support expectations explicitly — "best effort, no SLA" is fine if stated.
- [ ] Trademark check for the project name.

## Operating a Project

- Triage on a schedule (weekly minimum); label and close stale issues with kindness.
- Publish a roadmap and release cadence; ship predictably even if slowly.
- Review PRs within ~2 weeks; even a "thanks, queued" reply matters.
- Recognize contributors in release notes; promote consistent contributors to triagers/maintainers.
- Security: published `SECURITY.md` with disclosure address; respond within 48 hrs; coordinate CVEs via GitHub Security Advisories.
- Burn-out prevention: more maintainers, paid time, or sunset the project honestly.

## Corporate OSS Policy Essentials

- Approved-licenses list and request process for exceptions.
- Contribution policy: when employees need approval, when they can contribute on personal time.
- Outbound IP review for projects released by the company.
- Funding upstream: GitHub Sponsors / Open Collective for critical dependencies.
- Track strategic dependencies; have a fork/hire/sponsor plan if a maintainer disappears.

## Anti-Patterns

- Drive-by PRs that ignore `CONTRIBUTING`.
- Demanding fixes without offering one ("entitled user" syndrome).
- Forking to avoid upstreaming, then maintaining a private patchset forever.
- Releasing internal code with no docs, no license, no support — and then ghosting issues.
- Adopting copyleft into a closed product without legal review.
- Vendoring a dependency to avoid an upgrade — you've now adopted it.
- Using `*` version pins; tracking moving targets across the supply chain.

## Quality Gates

- Every dependency has a known license, owner, and supported version.
- Outbound contributions follow the same review bar as internal code.
- Released projects have CI, security policy, and at least one backup maintainer.
- License-compliance check is part of the release pipeline.

## References

- GitHub Open Source Guides — https://opensource.guide/
- "Producing Open Source Software" — Karl Fogel
- TODO Group — Open Source Program Office resources
- SPDX license list — https://spdx.org/licenses/
- Sigstore / SLSA for supply-chain integrity

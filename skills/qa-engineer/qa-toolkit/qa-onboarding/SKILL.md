---
name: qa-onboarding
description: Onboard a new QA engineer (or developer rotating into QA) from Day 1 to productive in 30 days — access, environments, codebase tour, first bug, first test, first ride-along. Use when hiring or reorging.
source: self
date_added: 2026-05-01
---

# QA Onboarding Plan

A measurable 30-day onboarding that turns "new hire signed offer" into "shipping defect-finding, defect-fixing work" without throwing them at the deep end.

## Stack Baseline (2026)

| Concern | Default |
| --- | --- |
| Tracker | GitHub Project / Jira / Linear board "Onboarding: <name>" |
| Buddy system | Assigned buddy from same area; weekly 1:1 with manager |
| Sources | KB pages, runbooks, recorded demos, Loom walkthroughs |
| Productivity signal | First merged PR by D7; first independent test by D14; first owned area by D30 |

## When to Use

- New QA hire, intern, contractor.
- Developer rotating into QA / QA into developer team.
- Re-onboarding after long leave or org change.
- Rebuilding ownership after a team reshuffle.

## 30-Day Plan

### Day 1 — Welcome & Access

- Laptop, accounts, MFA, hardware AT (NVDA on Windows VM, VoiceOver Mac).
- Org chart + product mental model walkthrough (60 min).
- Buddy intro; manager 1:1 cadence agreed.
- Read: KB **Getting Started** (onboarding, tools, environments).
- Outcome: ✅ Can clone repo, run local app, log into staging.

### Day 2–3 — Codebase + Environments

- Run all test suites locally and in CI; observe outputs and reports.
- Tour environments: ephemeral PR preview, staging, perf, prod (read-only).
- Read: architecture diagram, glossary, top 10 risks.
- Outcome: ✅ Can run any test suite; describe what each layer covers.

### Day 4–5 — First Bug

- Pair with buddy on triage queue; pick a `good-first-bug` defect.
- File one bug using the template after a brief exploratory session.
- Outcome: ✅ One filed bug at quality bar; 1 reproduced existing bug.

### Week 2 — First Test

- Add one parameterized test to an existing suite (unit or component).
- Add one E2E test for a happy path.
- Pair on a code review of an open PR's tests.
- Outcome: ✅ First merged test PR.

### Week 3 — Ride-along

- Shadow a release readiness review.
- Shadow on-call during a deploy window.
- Run a 60-min exploratory charter on an unfamiliar area; debrief.
- Outcome: ✅ Authored an exploratory session report; 2 findings.

### Week 4 — Own a slice

- Take ownership of a small surface (1 component or 1 endpoint suite).
- Update its KB page; add 1 missing test category (e.g., negative paths).
- Present a 10-min lightning talk: "what surprised me in week 1–4".
- Outcome: ✅ Listed in CODEOWNERS for the slice; metrics dashboard bookmarked.

## Onboarding Tracker (sample)

```
Day 1
  [x] Laptop / MFA / SSO
  [x] Repos cloned (web, orders-api, infra)
  [x] Local app running (docker-compose)
  [x] Read: docs/qa/getting-started/*
Day 2
  [ ] Run unit + component + e2e suites
  [ ] Open Tempo/Grafana; bookmark dashboards
Day 3
  [ ] Tour staging; create test order; trigger a refund
...
Week 4
  [ ] Lightning talk
  [ ] CODEOWNERS PR for owned slice
```

## Skill Inventory (assess at D14 + D30)

| Area | Day 14 target | Day 30 target |
| --- | --- | --- |
| Bug filing quality | usable, occasional rework | template-perfect; severity/priority correct |
| Test design (EP/BVA/Decision) | applies to simple inputs | applies to multivariable + decision tables |
| Automation framework | reads tests, fixes obvious | adds new tests independently |
| Trace + log correlation | uses trace IDs | drills from failed test to backend root cause |
| Exploratory testing | follows charter | writes own charter; debriefs |
| Domain knowledge | 1 surface | 2–3 surfaces; can debate trade-offs |
| Tooling | runs locally | adds CI step; tunes flake quarantine |

## Common Pitfalls

| Pitfall | Fix |
| --- | --- |
| Drink-from-firehose Day 1 | 30-min orientation + tracker; the rest stays referenceable |
| No buddy | Single source of "stupid questions"; daily 15-min standup |
| First task = "fix the test suite" | Start with usage; ownership comes after fluency |
| No measurable outcomes | Track concrete artifacts (PRs, bugs, tests, charters) |
| Onboarding doc rot | Pair the new hire with updating the docs they used |
| Skipping AT setup | NVDA/VoiceOver day-1; required for any UI work |
| No exposure to prod observability | Bookmark Grafana/Tempo/Sentry on day 2 |
| No domain immersion | Ride-along on at least 2 customer-impacting events |

## Output Format

```
Onboarding: Sam Park (QA II)  Start: 2026-05-04
Buddy: @alex   Manager: @priya
Status @ Day 30:
  PRs merged: 5 (3 tests, 2 docs)
  Bugs filed (S1–S2): 4 (all reproduced)
  Owned area: orders-api refunds suite
  Next 30 days: lead pre-launch bug bash; co-author perf baseline for refunds
```

## References

- Microsoft — *The Manager's Path* (onboarding)
- *The Effective Engineer* — E. Lau
- Backstage onboarding modules
- ISO/IEC/IEEE 24765 (vocabulary)
- Cem Kaner — *Testing Computer Software* (skill development)

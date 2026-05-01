---
name: examples
description: Example outputs for the test-strategy skill. Use when you want a concrete testing plan with pyramid ratios, risk-based coverage, and fixture strategy.
---

# Test Strategy Examples

Use the example in this folder as a model for planning tests around risk instead of chasing blanket coverage.

## Included Artifact

- `example-output.md`: an authentication test strategy with unit, integration, and E2E split, high-risk areas, coverage targets, and data strategy

## Adapt This Pattern

- set coverage expectations by failure impact, not by one global percentage alone
- define the test pyramid explicitly so the team can see where most effort should land
- call out security, performance, and data-integrity risks separately when they dominate the feature
- include fixtures, factories, and mocks so the strategy is actionable for the people writing tests
